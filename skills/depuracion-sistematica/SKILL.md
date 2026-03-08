---
name: depuracion-sistematica
description: Investiga un fallo cuya causa se desconoce (lo reproduce, lo reduce, reúne evidencia y contrasta hipótesis de una en una) hasta demostrar la causa raíz, y solo entonces lo arregla con un test de regresión. Entrega un informe con reproducción, experimentos, causa y arreglo. Úsala cuando el usuario diga «esto falla y no sé por qué», «a veces peta», «funciona en local pero no en producción», «encuentra el bug», «debug this» o «why is this failing?», y ante un test que falla sin explicación. No la uses cuando la causa ya se conoce y solo falta implementar el arreglo, ni para revisar un cambio en busca de fallos potenciales.
---

# Depuración sistemática

## Cuándo usarla

Cuando algo falla y no se sabe por qué: un error en producción, un test que se pone rojo sin explicación, un comportamiento intermitente, un «en mi máquina funciona». Se parte de un síntoma y se llega a una causa demostrada.

Una regla gobierna todo el procedimiento: **sin causa reproducida no hay arreglo**. Un cambio que hace desaparecer el síntoma sin que sepas explicar por qué es un segundo problema, no una solución.

No la uses en estos casos:

- **La causa ya se conoce** y solo falta implementar la corrección.
- **Se pide revisar un cambio** en busca de fallos posibles. Ahí no hay síntoma del que partir.
- **Se pide explicar un mensaje de error** o una traza sin investigar nada. Responde directamente.

## Procedimiento

1. **Define el síntoma.**
   Escribe qué se esperaba, qué ocurre, dónde (entorno, versión, commit) y desde cuándo. Pide el mensaje de error literal y la traza completa. Un resumen como «da un 500» no basta.
   Separa lo que alguien ha observado de lo que alguien ha interpretado.
   Avanza cuando puedas escribir «esperado X, observado Y, en Z».

2. **Reproduce.**
   Consigue un comando o una secuencia que provoque el fallo a voluntad en un entorno donde puedas experimentar. Lo ideal es un test que falla. La forma de ejecutar el proyecto y sus tests sale de `AGENTS.md`, `CLAUDE.md`, `package.json`, `Makefile` o el fichero de build.
   - Si es intermitente, ejecútalo en bucle y mide: «falla 3 de 50». Esa frecuencia es la línea base para saber después si un cambio influye.
   - Si no falla en local, las diferencias con el entorno donde sí falla son la lista de sospechosos: datos, configuración, versiones, concurrencia, volumen, reloj. Pide logs, la entrada exacta y la configuración efectiva. No experimentes contra producción ni con sus datos.
   - Si no logras reproducirlo, detente aquí. Entrega el estado de la investigación y propón qué traza o qué dato permitiría reproducirlo. No arregles a ciegas.

   Avanza cuando el fallo aparezca cuando tú quieras.

3. **Reduce.**
   Quita todo lo que no haga falta para que falle: datos, pasos, configuración, capas. Por mitades, comprobando tras cada recorte que sigue fallando.
   Conserva un caso de control que no falla y se parece lo más posible al que falla. La diferencia entre ambos acota la causa.
   Si antes funcionaba, el historial también se reduce: `git bisect` con la reproducción como criterio encuentra el commit que lo introdujo.
   Avanza cuando quitar cualquier cosa más haga desaparecer el fallo.

4. **Reúne evidencia antes de teorizar.**
   Lee el error entero. La causa suele estar en la primera excepción de la cadena, no en la última.
   Sigue el dato desde la entrada y localiza el último punto donde es correcto y el primero donde ya no lo es. Añade trazas temporales en las fronteras si hace falta, marcadas para retirarlas.
   Mira qué cambió hace poco: código, dependencias, configuración, datos.
   Avanza cuando puedas señalar el tramo donde lo correcto se vuelve incorrecto.

5. **Formula hipótesis y ordénalas.**
   Escribe todas las explicaciones compatibles con la evidencia, sin quedarte en la primera. Para cada una, qué se observaría si fuera cierta y qué si fuera falsa. Una hipótesis que no predice nada observable no sirve.
   Ordénalas por probabilidad y por coste de comprobarlas. Empieza por la que más descarta con menos esfuerzo.

6. **Un experimento cada vez.**
   Escribe la predicción antes de ejecutar. Cambia una sola variable. Apunta el resultado, también cuando descarta la hipótesis.
   Deshaz el cambio del experimento antes de pasar al siguiente. Los cambios de prueba acumulados son la forma habitual de «arreglar» algo sin saber cómo.
   Si tres hipótesis seguidas resultan falsas, vuelve al paso 4. Te falta evidencia, no ideas.

7. **Demuestra la causa raíz.**
   Está demostrada cuando puedes encender y apagar el fallo: con la condición falla, sin ella no, y al devolverla falla otra vez. En un intermitente, cuando la frecuencia cambia con claridad respecto a la línea base (de 3 de 50 a 0 de 200).
   Pregunta «¿por qué?» una vez más. Si la causa es «llega un nulo», la raíz es por qué llega. Para donde el arreglo deja de estar al alcance del encargo, y dilo.
   No avances al arreglo con una causa «probable».

8. **Arregla con un test de regresión.**
   Primero el test, sacado de la reproducción reducida, y míralo fallar con el código sin arreglar. Después, el cambio mínimo en la causa, no en el punto donde revienta.
   Ejecuta el test, el caso de control y los tests de la zona. Retira las trazas temporales.
   Si el arreglo es grande, arriesgado o toca decisiones de diseño, preséntalo antes de aplicarlo.

9. **Busca el mismo fallo en código hermano.**
   Busca por el patrón que causó el fallo y no por el nombre de la función: otras llamadas a la misma API, copias del mismo bloque, otros consumidores del mismo dato.
   Informa de lo que encuentres. Arréglalo solo si entra en el encargo.

Las técnicas de cada paso (bisección, intermitentes, diferencias entre entornos) están en `referencias/tecnicas.md`.

## Qué entregas

Un informe con la estructura de `plantillas/informe-de-fallo.md`:

1. **Síntoma.** Esperado, observado, dónde y desde cuándo.
2. **Reproducción.** Comando o pasos, y frecuencia si es intermitente.
3. **Experimentos.** Tabla con hipótesis, predicción, cambio hecho, resultado y conclusión. Incluye las descartadas.
4. **Causa raíz.** «Demostrada» o «No demostrada», con la evidencia que lo sostiene.
5. **Arreglo y test de regresión.** Qué cambió, qué test lo protege, y la salida del test antes y después.
6. **Código hermano.** Dónde se buscó y qué se encontró.

Distingue siempre lo que has observado tú de lo que te han contado.

Si te detuviste sin causa, el informe lo dice en la primera línea, lista lo descartado y termina con el dato concreto que hace falta para continuar. No incluye ningún cambio en el código de producción.

## Errores frecuentes

- **Proponer un arreglo al leer el mensaje de error,** antes de reproducir.
- **Cambiar varias cosas a la vez.** Si el fallo desaparece, no sabes cuál fue.
- **Parchear el síntoma:** un `try/catch`, un reintento, una espera o una comprobación de nulo donde revienta, en lugar de corregir donde nace el dato incorrecto.
- **Tomar una correlación por causa.** «Empezó tras el despliegue» sirve para ordenar hipótesis, no como prueba.
- **Dar por arreglado un intermitente con cinco ejecuciones limpias** cuando fallaba una de cada veinte.
- **Dejar trazas o cambios de experimento en el código.**
- **Afirmar «arreglado» sin haber visto fallar el test de regresión** antes del arreglo.

## Ficheros de apoyo

- [Técnicas de depuración por situación](referencias/tecnicas.md)
- [Plantilla del informe de fallo](plantillas/informe-de-fallo.md)
