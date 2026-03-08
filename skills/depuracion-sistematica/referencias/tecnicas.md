# Técnicas de depuración por situación

Consulta la sección que corresponda al paso en el que estás. Los ejemplos son ilustrativos.

## Bisección

Sirve para cualquier cosa que se pueda partir en dos: datos de entrada, pasos de una secuencia, configuración, capas y commits.

- **Datos.** Parte el fichero o el lote por la mitad conservando una estructura válida. Quédate con la mitad que falla y repite.
- **Pasos.** Si falla tras diez operaciones, prueba con las cinco últimas. Averigua qué estado previo es imprescindible.
- **Configuración.** Parte de la configuración que funciona y activa las diferencias por mitades.
- **Historial.** Si existe un commit donde funcionaba:

```bash
git bisect start
git bisect bad                    # el commit actual falla
git bisect good <commit-que-funcionaba>
git bisect run <comando-de-reproduccion>
git bisect reset                  # vuelve al punto de partida
```

`git bisect run` necesita un comando que salga con 0 cuando funciona y con otro código cuando falla. Hazlo con el árbol de trabajo limpio: la bisección cambia de commit en cada paso. Si hay cambios sin confirmar, pregunta antes cómo guardarlos.

## Comparar con un caso que funciona

Cuando hay un caso bueno y uno malo, la causa está en lo que los distingue. Haz la lista completa de diferencias antes de sospechar de ninguna.

| Dimensión | Qué comparar |
|---|---|
| Entrada | Tamaño, codificación, campos ausentes, valores en el límite, orden |
| Código | Commit exacto, ramas de configuración, banderas de funcionalidad |
| Dependencias | Versiones resueltas (fichero de bloqueo), no las declaradas |
| Entorno | Variables de entorno, zona horaria, idioma, sistema de ficheros, permisos |
| Estado | Datos previos en base de datos, cachés, ficheros temporales |
| Carga | Peticiones simultáneas, volumen de datos, tiempos de respuesta de terceros |

Iguala las dimensiones de una en una hasta que el caso bueno falle o el malo funcione.

## Seguir el dato

1. Elige un valor concreto que sale mal y un identificador para seguirlo.
2. Marca las fronteras que cruza: entrada, validación, lógica, persistencia, salida.
3. Observa el valor a cada lado de la frontera central. Si ahí ya está mal, la causa está antes. Si está bien, después.
4. Repite sobre la mitad que queda.

Las trazas temporales llevan una marca fácil de buscar (por ejemplo `DEBUG-TMP`) para retirarlas todas al terminar. No registres datos personales ni secretos: basta con identificadores, tamaños y tipos.

## Fallos intermitentes

Primero mide la frecuencia con un bucle sobre la reproducción. Después busca qué la mueve.

| Causa habitual | Cómo se delata | Experimento |
|---|---|---|
| Orden de ejecución de los tests | Falla en la suite y no aislado, o al revés | Ejecutar aislado, en otro orden o con una semilla fija |
| Estado compartido que no se limpia | Falla solo la segunda vez | Ejecutar dos veces seguidas sin reiniciar |
| Tiempo | Falla a ciertas horas, en cambio de día o con máquinas lentas | Fijar el reloj en el instante sospechoso |
| Carrera entre tareas | La frecuencia cambia con la carga | Forzar el orden con una barrera o una pausa en un punto concreto |
| Recurso externo | Coincide con latencia o errores de un tercero | Sustituirlo por un doble que responda lento o con error |
| Límite de recursos | Aparece tras un tiempo en marcha | Vigilar memoria, descriptores y conexiones abiertas |

Una pausa añadida para «forzar» la carrera es un experimento. Nunca es el arreglo.

Para dar por demostrada la causa, la frecuencia tiene que cambiar con claridad. Si fallaba 3 de 50, hacen falta bastantes más de 50 ejecuciones limpias para creérselo.

## Funciona en local y no en otro entorno

Sospecha por este orden, del más barato de comprobar al más caro:

1. **No es el mismo código.** Confirma el commit o la versión desplegada.
2. **No es la misma configuración.** Variables de entorno, ficheros de configuración, banderas.
3. **No son las mismas dependencias.** Versiones resueltas, imagen base, versión del intérprete o del compilador.
4. **No son los mismos datos.** Un registro que en local no existe: nulos, duplicados, formatos antiguos, volumen.
5. **No es el mismo entorno.** Zona horaria, idioma, mayúsculas en nombres de fichero, permisos, red, límites de memoria.
6. **No es la misma concurrencia.** Varias instancias, varias peticiones a la vez, trabajos programados.

Pide evidencia del entorno que falla (logs, configuración efectiva, la entrada exacta) antes de intentar reproducir a ciegas. Los datos reales se piden saneados o se sustituyen por un ejemplo sintético con el mismo tamaño, tipo y forma.

## Cuando no se reproduce

Deja preparado lo que permitiría cazarlo la próxima vez:

- Qué traza añadir y en qué punto, con qué identificadores.
- Qué dato pedir a quien lo sufre: hora exacta, entrada, versión, qué hizo justo antes.
- Qué hipótesis quedan abiertas y qué observación descartaría cada una.

## Cuando llevas demasiado tiempo

- Vuelve a leer el error desde el principio, entero. Con frecuencia la respuesta estaba ahí.
- Comprueba las suposiciones que no has verificado: que se ejecuta el código que crees, que el fichero que editas es el que se carga, que el test que lanzas es el que falla.
- Explica el problema por escrito, paso a paso. El hueco en la explicación suele ser el sitio donde mirar.
- Si sigues sin avanzar, para y enseña al usuario lo que tienes: evidencia, hipótesis descartadas y la siguiente que probarías.
