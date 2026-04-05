---
name: refactor-seguro
description: Cambia la estructura de un código sin cambiar su comportamiento. Fija antes ese comportamiento con tests de caracterización y avanza en pasos pequeños y reversibles, un tipo de cambio cada vez, comprobando tras cada uno. Entrega el código refactorizado y el registro de pasos. Úsala cuando el usuario pida «refactoriza esto», «limpia este código sin romper nada», «extrae esta clase», «simplifica esta función», «refactor this» o «clean this up without changing behavior». No la uses para corregir un fallo, para añadir funcionalidad ni para entender un código desconocido que todavía no se va a modificar.
---

# Refactor seguro

## Cuándo usarla

Cuando hay que cambiar cómo está escrito un código sin cambiar lo que hace: extraer, renombrar, mover, partir una función o una clase, quitar duplicación, aplanar condicionales. Al terminar, el comportamiento observable (resultados, errores, efectos y el orden en que ocurren) es el mismo que al empezar.

No la uses en estos casos:

- **Corregir un fallo o añadir funcionalidad.** Cambian el comportamiento. Si el encargo mezcla las dos cosas, sepáralo en dos trabajos con verificación propia y nunca los hagas a la vez.
- **Código que todavía no se entiende.** Si no sabes quién lo llama ni qué hace, primero hay que levantar el mapa.
- **Reescribir.** Sustituir un módulo por otro nuevo no tiene pasos pequeños ni equivalencia que comprobar paso a paso.
- **Optimizar** cuando el cambio altera algo observable, como el orden de los resultados o el consumo de un recurso que otros vigilan.

## Procedimiento

1. **Acota el objetivo y el perímetro.**
   Escribe qué estructura quieres al final y qué cambio futuro facilita. Un refactor sin motivo no se termina nunca.
   Localiza quién usa lo que vas a tocar: llamadores, tests, y también referencias por nombre en configuración, serialización, reflexión o plantillas.
   Si cambia algo que ven terceros (una API exportada, un esquema, un formato guardado), deja de ser un asunto interno. Pregunta antes de seguir.
   Mira `git status`. Si hay cambios ajenos en el árbol, identifícalos para no arrastrarlos ni perderlos.

2. **Establece la línea de base.**
   Localiza los comandos de tests, de compilación o tipos y de lint en `AGENTS.md`, `CLAUDE.md`, `package.json`, `Makefile` o el fichero de build, y ejecútalos.
   Apunta qué pasa y qué falla ya. Si hay rojos en la zona que vas a tocar, detente: no podrás distinguir lo que rompas tú de lo que ya estaba roto.
   Avanza cuando tengas un comando que termina en verde sobre la zona.

3. **Fija el comportamiento con tests de caracterización.**
   Lee las aserciones de los tests existentes de la zona. Que una línea se ejecute en un test no significa que esté protegida.
   Donde no alcancen, escribe tests de caracterización por el punto público más cercano: llaman al código tal como está y fijan lo que devuelve hoy, sea o no lo «correcto». Cubre el camino normal, un valor límite, un error y, si importan, los efectos y su orden.
   Comprueba que protegen: altera a propósito una línea del código que vas a mover, mira que algún test se pone rojo y deshaz la alteración.
   Si aparece un comportamiento que parece un fallo, caracterízalo como está y apúntalo para el informe. No lo corrijas aquí.
   Avanza cuando romper a propósito el código que vas a mover ponga rojo algún test.

4. **Planifica los pasos.**
   Una lista de movimientos, cada uno de un solo tipo (extraer, renombrar, mover, cambiar una firma) y cada uno con el código compilando y los tests en verde al terminar. El catálogo, con la trampa de cada movimiento, está en `referencias/movimientos.md`.
   Primero los que no cambian interfaces. Los cambios de firma se hacen dejando convivir lo viejo y lo nuevo hasta migrar a todos los llamadores.

5. **Ejecuta un paso cada vez.**
   Haz el movimiento, compila y ejecuta los tests de la zona.
   - **Verde:** tienes un punto de retorno. Si el usuario ha autorizado commits, haz uno por paso. Si no, apunta el paso y continúa.
   - **Rojo:** deshaz ese movimiento entero. No lo arregles hacia delante. Busca un paso más pequeño.

   Reglas del ciclo:
   - Producción y tests no se tocan en el mismo paso, salvo renombrados mecánicos que obliguen a ello.
   - Si un test de caracterización necesita otro valor esperado, has cambiado el comportamiento. Deshaz.
   - Para renombrar y mover, usa la herramienta de refactor del lenguaje o del proyecto si existe. Se equivoca menos que una sustitución de texto.
   - Para deshacer, revierte solo las líneas del último paso. Nunca `git checkout .`, `git reset --hard` ni `git stash` sobre un árbol con cambios ajenos.

6. **Cierra con una revisión del diff completo.**
   Ejecuta la suite entera. Después lee el diff total buscando cambios de comportamiento que se hayan colado: condiciones alteradas, valores por defecto, orden de los efectos, gestión de errores, visibilidad de símbolos.
   Comprueba que ningún test anterior ha cambiado su valor esperado.
   Si el objetivo no se ha alcanzado del todo, di qué falta. Un refactor a medias y en verde vale más que uno completo y sin comprobar.

## Qué entregas

El código refactorizado, sin commit salvo que te lo pidan, y este registro:

1. **Objetivo.** Estructura buscada y qué queda fuera.
2. **Línea de base.** Comando y resultado antes de empezar.
3. **Tests de caracterización añadidos,** con lo que fija cada uno.
4. **Pasos:**

   | N.º | Movimiento | Dónde | Comprobación |
   |---|---|---|---|
   | 1 | Extraer función `parse_header` | `import/reader.py` | 34 tests en verde |

   La fila es un ejemplo.
5. **Verificación final.** Comando de la suite completa y resultado.
6. **Fuera de alcance.** Fallos sospechosos encontrados, comportamientos raros que se han conservado a propósito y mejoras que quedan pendientes.

Si te detuviste (base roja, imposible caracterizar, interfaz pública afectada), dilo al principio y explica qué hace falta para continuar.

## Errores frecuentes

- **Mover código primero y escribir los tests después.** Esos tests fijan el comportamiento nuevo, no el original, y no demuestran equivalencia.
- **Arreglar un fallo «de paso».** Quien revise no podrá separar el cambio de estructura del cambio de comportamiento, y si algo se rompe no sabrá cuál revertir.
- **Actualizar los valores esperados de los tests** para que vuelvan a pasar.
- **Pasos grandes.** Mover, renombrar y cambiar la firma a la vez deja sin saber qué rompió qué.
- **Arreglar hacia delante un paso en rojo** en lugar de deshacerlo.
- **Renombrar con buscar y reemplazar** sin mirar cadenas, configuración ni plantillas que usan el nombre.
- **Ampliar el perímetro** porque el fichero de al lado «también está feo».
- **Una restauración global de git** que se lleva cambios que no eran tuyos.

## Ficheros de apoyo

- [Catálogo de movimientos, con sus trampas y su comprobación](referencias/movimientos.md)
