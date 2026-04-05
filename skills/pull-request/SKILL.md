---
name: pull-request
description: Prepara una pull request. Repasa la lista previa (tests, lint, autorrevisión del diff, tamaño) y redacta título y descripción con qué cambia, por qué, cómo probarlo y riesgos, enlazando la incidencia. Entrega el texto listo para pegar y solo crea la PR si el usuario lo pide. Úsala cuando el usuario pida «prepara la PR», «abre una pull request», «escribe la descripción del PR», «open a PR» o «draft the pull request», y al terminar una rama. No la uses para revisar a fondo el código de un cambio, para redactar mensajes de commit ni para fusionar ramas.
---

# Pull request

## Cuándo usarla

Cuando una rama está terminada, o casi, y hay que pedir revisión: comprobar que está en condiciones y redactar el título y la descripción.

Por defecto se entrega el texto. La PR solo se crea si el usuario lo pide con esas palabras («abre la PR», «créala»). «Prepara la PR» y «escribe la descripción» piden texto.

No la uses en estos casos:

- **Revisar a fondo el código.** La autorrevisión de aquí es una pasada de higiene y no busca fallos de lógica.
- **Escribir mensajes de commit o reorganizar el historial.** La descripción cuenta la rama entera, no cada commit.
- **Fusionar, aprobar o cerrar una PR.**

## Procedimiento

1. **Determina la base y el contenido.**
   La base es la rama de destino que diga el usuario. Si no dice nada, la rama por defecto del remoto (`git symbolic-ref refs/remotes/origin/HEAD` la devuelve cuando está definida). Si hay dos destinos razonables, como la principal y una de versión, y cambian los commits que entran, pregunta.

   ```bash
   git log --oneline <base>..HEAD
   git diff --stat <base>...HEAD
   git status -sb
   ```

   Lo que está sin confirmar no forma parte de la PR. Díselo al usuario y no lo describas como si entrara.
   Avanza cuando tengas la lista de commits y de ficheros que verá quien revise.

2. **Pasa la lista previa.**
   Cuatro comprobaciones, y de cada una se apunta el resultado observado.

   | Comprobación | Qué haces |
   |---|---|
   | Tests | Ejecuta el comando del proyecto. Búscalo en `AGENTS.md`, `CLAUDE.md`, `package.json`, `Makefile` o el fichero de build |
   | Lint y formato | Igual, con el comando del proyecto |
   | Autorrevisión | Lee el diff entero buscando trazas de depuración, código comentado, pendientes nuevos sin incidencia, ficheros que no pertenecen al cambio, secretos o datos reales, formateos masivos mezclados y tests desactivados |
   | Tamaño | Cuenta líneas y ficheros sin generados ni ficheros de bloqueo. Como orientación, si pasa de unas 400 líneas de cambio real o tiene más de un propósito, propón por dónde dividirla |

   Si algo falla o no se puede ejecutar, no lo arregles en silencio ni lo escondas. Informa. La descripción dice la verdad: «lint pendiente, falta el ejecutor» es aceptable, y «todo pasa» sin haberlo ejecutado no lo es.
   No reorganices commits ni toques la rama para preparar el texto.

3. **Reúne el porqué.**
   La incidencia sale del nombre de la rama, de los commits o de lo que diga el usuario. No inventes un número.
   Usa palabras de cierre automático (`Closes`, `Fixes`) solo si sabes que la PR resuelve la incidencia entera. Si no, `Refs`.
   El motivo y las alternativas descartadas salen de los commits, de la spec o de la conversación. Si no aparecen en ningún sitio, pregunta por qué se hizo así.

4. **Redacta el título y la descripción.**
   Si el repositorio tiene plantilla de PR (por ejemplo `.github/pull_request_template.md`), manda la suya. Si no, usa `plantillas/descripcion.md`. Mira PR anteriores para seguir el idioma y el formato del título.
   - **Título:** el efecto del cambio, en una línea de 72 caracteres como mucho.
   - **Qué cambia:** el efecto visible, en pocas viñetas. No es una lista de ficheros.
   - **Por qué:** el problema que resuelve, la incidencia y, si la hubo, la alternativa descartada.
   - **Cómo probarlo:** pasos que alguien pueda repetir, con comandos reales y el resultado esperado de cada uno.
   - **Riesgos:** qué podría romperse y a quién afecta, si hay migraciones o cambios de configuración, y cómo se revierte.
   - **Notas para quien revisa:** por dónde empezar, qué merece más atención y qué parte es mecánica.
   - **Lista previa:** el resultado real del paso 2.

   Escribe para alguien que no ha visto la conversación ni conoce la tarea.

5. **Entrega el texto o crea la PR.**
   Por defecto, entrega título y descripción en un bloque que se pueda copiar, y termina.
   Si te pidieron crearla:
   - Comprueba que la rama está publicada y al día. Si no lo está, subirla es una acción externa: dilo y espera confirmación, salvo que la petición ya lo incluyera («sube la rama y abre la PR»).
   - Usa la herramienta del proyecto, por ejemplo la línea de comandos de la plataforma si está instalada y autenticada. Si no hay ninguna, entrega el texto y explica cómo crearla a mano.
   - Créala como borrador si la lista previa tiene pendientes.
   - Devuelve la URL que imprime la herramienta. No la compongas a mano.
   - No asignes revisores ni etiquetas, ni actives la fusión automática, sin que te lo pidan.

## Qué entregas

```text
Estado: borrador local (no se ha creado la PR)
Base: main · 4 commits · 9 ficheros · +182 -47

Lista previa
- Tests: pasan (make test, 212 tests)
- Lint: pendiente, no hay ejecutor en este entorno
- Autorrevisión: una traza de depuración en src/cart/add.ts:31
- Tamaño: adecuado, un solo propósito

Título
fix(cart): reject negative quantities

Descripción
(el texto completo, con las secciones del paso 4)
```

El bloque es un ejemplo. El estado es «borrador local» o «PR creada» con su URL. Debajo, si los hay: cambios locales que no entran en la PR y propuesta de división.

## Errores frecuentes

- **Abrir la PR cuando solo se pidió la descripción.** Crear una PR notifica a otras personas y no se deshace sin dejar rastro.
- **Describir trabajo que no está en la rama:** cambios sin confirmar o planes para después.
- **Escribir «tests en verde» sin haberlos ejecutado.**
- **Un «Cómo probarlo» que dice «ejecutar los tests».** Quien revisa necesita ver el comportamiento: pasos y resultado esperado.
- **Enumerar ficheros en lugar de efectos.** La lista de ficheros ya la da la plataforma.
- **Inventar el número de incidencia,** o cerrar con `Closes` una incidencia que la PR solo toca en parte.
- **Callar los riesgos para que la revisión vaya rápida.**
- **Hacer push o forzar un push sin avisar** para poder crear la PR.

## Ficheros de apoyo

- [Plantilla de descripción de pull request](plantillas/descripcion.md)
