---
name: commits-convencionales
description: Inspecciona los cambios locales, los agrupa en commits atómicos y redacta mensajes Conventional Commits con el porqué en el cuerpo. Entrega la propuesta de commits o los crea si se le pide; nunca hace push. Úsala cuando el usuario pida «haz commit», «commitea esto», «divide estos cambios en commits», «escríbeme el mensaje de commit», «commit this» o «split this into commits». No la uses para redactar la descripción de una pull request, para reescribir historial ya publicado ni para revisar el código en busca de fallos.
---

# Commits convencionales

## Cuándo usarla

Cuando hay cambios locales sin confirmar y toca convertirlos en historial: un commit, varios, o solo el texto de los mensajes.

Fija desde el principio qué te han pedido. «Escríbeme el mensaje» no autoriza a crear el commit. «Haz commit» sí, y ninguna de las dos autoriza a hacer push.

No la uses en estos casos:

- **Describir una rama entera a quien la va a revisar.** Eso es la descripción de una pull request, que cuenta el conjunto y cómo probarlo.
- **Reescribir commits ya publicados** con `rebase` o `--amend`. Cambia historial que otros pueden tener. Explica el riesgo y deja decidir al usuario.
- **Valorar si el código es correcto.** Aquí el diff se lee para agruparlo, no para buscarle fallos.

## Procedimiento

1. **Inspecciona antes de tocar el índice.**

   ```bash
   git status --short
   git diff --stat
   git diff --cached --stat
   git log --oneline -15
   ```

   El historial dice qué convención sigue ya el repositorio: idioma, tipos, ámbitos, longitud del título. Busca también reglas escritas en `AGENTS.md`, `CLAUDE.md`, la guía de contribución o la configuración de un validador de mensajes. La convención del repositorio manda sobre la de esta skill.
   Anota qué había ya en el índice. Lo que el usuario preparó a mano es una decisión suya y no se deshace.

2. **Aparta lo que no debe entrar.**
   - **Secretos y configuración local:** `.env`, claves, certificados, volcados de datos, ficheros `*.local.*`. Decide por el nombre y la ruta. No abras el fichero para comprobarlo ni muestres su contenido. Si alguno está ya en el índice, para y avisa con la ruta.
   - **Cambios ajenos:** ficheros que no reconoces como parte del trabajo en curso, como otra tarea, artefactos generados o ajustes del editor. Pregunta en lugar de suponer.
   - **Restos:** trazas de depuración, código comentado, ficheros temporales. Señálalos y no los borres sin permiso.

   Avanza cuando cada fichero modificado esté en «entra», «no entra» o «preguntar».

3. **Lee el diff de lo que entra y agrupa por intención.**
   Un commit atómico hace una sola cosa, se describe sin la conjunción «y» y se puede revertir sin llevarse otra por delante.
   - Un arreglo va con su test. Una funcionalidad va con sus tests y con la documentación que la describe.
   - Formato, renombrados y ficheros movidos van aparte de los cambios de comportamiento.
   - El refactor previo que hace posible un cambio va en su propio commit, antes.
   - Una actualización de dependencias va aparte, con su fichero de bloqueo.
   - Cada commit deja el proyecto compilando. Si dos cambios solo funcionan juntos, son un commit.

   Cuando dos intenciones comparten fichero, sepáralas por fragmentos con `git add -p`. Si los fragmentos están entrelazados y no puedes separarlos con seguridad, no lo fuerces: propón un solo commit y explica por qué.
   Ordena por dependencia, primero lo que los demás necesitan.

4. **Redacta cada mensaje.**

   ```text
   <tipo>(<ambito-opcional>): <descripcion-en-imperativo>

   <por-que-hacia-falta-el-cambio>

   <pies-opcionales>
   ```

   - **Tipo:** `feat` y `fix` vienen de la especificación. El resto (`docs`, `refactor`, `test`, `perf`, `build`, `ci`, `chore`) son convención extendida. Usa los que ya use el repositorio. La tabla para elegir está en `referencias/tipos-y-ejemplos.md`.
   - **Título:** qué efecto tiene el cambio, en imperativo, sin punto final y en 72 caracteres como mucho.
   - **Idioma:** el del historial. Si no hay historial, inglés.
   - **Cuerpo:** por qué hacía falta, qué problema había y qué se descartó. No repite el diff. Solo sobra cuando el título lo dice todo, como en una errata.
   - **Cambio incompatible:** `!` antes de los dos puntos y un pie `BREAKING CHANGE:` que diga qué tiene que hacer quien actualiza.
   - **Incidencias:** solo las que el usuario haya dado o figuren en la rama. No inventes números.

5. **Presenta el plan y, si te lo han pedido, ejecútalo.**
   Enseña los commits en orden, cada uno con sus ficheros o fragmentos y su mensaje. Si solo pidieron mensajes, termina aquí con el índice intacto.
   Si pidieron los commits y hay más de uno, o queda algún fichero en «preguntar», confirma el plan antes de crear nada. Con un único commit sin dudas no hace falta.
   Para cada commit prepara solo sus rutas o fragmentos, con rutas explícitas. Nunca `git add -A` ni `git add .`. Revisa `git diff --cached` y crea el commit.
   Si un hook de pre-commit falla, arregla la causa o detente. No lo saltes con `--no-verify`.

6. **Comprueba y cierra.**
   Mira `git log --oneline` y `git status --short`, e informa de lo que ha quedado fuera.
   Si el proyecto tiene un comando de tests rápido (búscalo en `AGENTS.md`, `CLAUDE.md`, `package.json`, `Makefile` o el fichero de build), ejecútalo sobre el estado final. No afirmes que cada commit intermedio pasa los tests si no lo has comprobado uno a uno.
   No hagas push. No uses `--amend` ni `rebase` sobre commits que existían antes de empezar, salvo petición expresa.

## Qué entregas

Por cada commit, en orden de aplicación:

```text
1. fix(cart): reject negative quantities            [creado a1b2c3d]
   Ficheros: src/cart/add.ts, test/cart/add.test.ts

   fix(cart): reject negative quantities

   A negative quantity reduced the cart total and could bring it below
   zero. Validate the quantity before adding the line.

   Refs: #123
```

El bloque es un ejemplo. El estado es «propuesto» o «creado» con el identificador corto que devuelve git.

Después de la lista:

- **Excluidos.** Rutas que no han entrado y por qué. Los ficheros sensibles se nombran solo por su ruta.
- **Comprobación.** Comando de tests ejecutado y resultado, o que no se ejecutó.
- **Push.** Una línea que recuerde que no se ha hecho.

## Errores frecuentes

- **`git add -A` y un commit que se llama «varios cambios».** No se puede revertir ni revisar por partes.
- **Arrastrar lo que otra persona dejó en el árbol o en el índice.**
- **Abrir un `.env` «para ver si es sensible».** Por el nombre ya lo es.
- **Título que cuenta la acción sobre los ficheros** («update utils») en lugar del efecto del cambio.
- **Cuerpo que enumera lo que el diff ya enseña** y calla el motivo.
- **Separar el arreglo de su test.** Queda un commit con un arreglo sin prueba o con un test rojo.
- **Llamar `feat` a un cambio interno,** o no marcar como incompatible un cambio que rompe a quien lo consume.
- **Crear el commit cuando solo se pidió el mensaje,** o hacer push «para dejarlo terminado».

## Ficheros de apoyo

- [Tipos, pies, cambios incompatibles y ejemplos de mensajes](referencias/tipos-y-ejemplos.md)
