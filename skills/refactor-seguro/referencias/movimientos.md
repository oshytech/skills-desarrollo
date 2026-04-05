# Catálogo de movimientos

Cada movimiento es un paso de un solo tipo. La columna «Trampa» dice cómo puede cambiar el comportamiento sin que lo pretendas, y «Comprobación» qué mirar justo después. Los ejemplos son ilustrativos.

## Movimientos básicos

| Movimiento | Cuándo | Trampa | Comprobación |
|---|---|---|---|
| Extraer función | Un bloque hace una cosa con nombre propio | El bloque leía o modificaba variables del entorno. Al extraerlo cambia cuándo se evalúa algo o deja de modificarse el original | Mismos resultados y mismo número de efectos: llamadas, escrituras, eventos |
| Extraer variable | Una expresión se repite o necesita nombre | La expresión tenía efectos o era costosa, y ahora se evalúa una vez donde antes eran varias, o al revés | Casos donde la expresión se evaluaba cero veces o más de una |
| Poner en línea | Una función o variable ya no aporta nada | La función se usaba en más sitios, o por nombre desde configuración | Buscar todas las referencias, también en texto |
| Renombrar | El nombre engaña | El nombre aparece en cadenas: serialización, rutas, consultas, plantillas, reflexión, claves de configuración | Compilar, tests y búsqueda textual del nombre antiguo |
| Mover a otro módulo | La pieza está en el sitio equivocado | Efectos al importar, dependencias circulares, visibilidad distinta en el destino | Arranque de la aplicación y tests de los consumidores originales |
| Cambiar una firma | Sobra, falta o está mal ordenado un parámetro | Llamadores con argumentos por posición, valores por defecto, llamadas dinámicas | Cambio en paralelo (más abajo) y compilar entre fases |
| Guardas en lugar de condicionales anidados | Mucho anidamiento | El orden de las condiciones cambia cuáles se evalúan. Si alguna tiene efectos o puede lanzar, cambia el comportamiento | Casos donde la primera condición es falsa y la segunda lanzaría |
| Quitar duplicación | Dos bloques iguales | No eran iguales: diferían en un detalle que era deliberado | Comparar los dos bloques línea a línea y caracterizar los dos antes de unificar |
| Partir una clase | Una clase tiene dos responsabilidades | Estado compartido entre las dos mitades, orden de inicialización | Tests de los consumidores de ambas mitades |
| Borrar código muerto | Nadie lo usa | Sí se usa: por reflexión, desde otro repositorio, desde una tarea programada o una plantilla | Búsqueda textual, puntos de entrada declarados en configuración y, si hay dudas, preguntar |
| Inyectar una dependencia | El código crea dentro lo que necesita | El valor por defecto no es exactamente el que se creaba antes: otra configuración, otro ciclo de vida | El camino normal y el camino en que la dependencia falla |

## Cambio en paralelo

Para cambios que afectan a muchos llamadores (una firma, un nombre público, una estructura de datos) sin un paso gigante:

1. **Expandir.** Añade lo nuevo junto a lo viejo. Lo viejo delega en lo nuevo o al contrario. Nada se rompe.
2. **Migrar.** Cambia los llamadores de uno en uno, o por grupos pequeños. Tests en verde tras cada grupo.
3. **Contraer.** Cuando ya nadie usa lo viejo, bórralo. Compruébalo antes con una búsqueda.

Cada fase es un punto de retorno. Si el trabajo se interrumpe a mitad de la migración, el código sigue funcionando.

## Tests de caracterización

Sirven para fijar lo que el código hace hoy, no lo que debería hacer.

1. Elige el punto público más cercano al código que vas a mover.
2. Llámalo con una entrada y escribe una aserción que sepas que falla, por ejemplo comparando con un valor imposible.
3. Ejecuta. El mensaje de fallo te dice el valor real.
4. Pon ese valor como esperado. El test pasa y queda fijado.
5. Repite con entradas que recorran las ramas: caso normal, límite y error.

Cuando la salida es grande (un informe, un documento, una estructura anidada), guarda la salida completa de la versión actual en un fichero y compara contra él después de cada paso.

Lo que no forma parte del contrato se neutraliza antes de fijar: fechas, identificadores generados, orden de colecciones sin orden definido. Fija el reloj, inyecta el generador u ordena antes de comparar.

Comprueba siempre que el test protege. Cambia una línea del código cubierto, mira que falla y restaura la línea.

## Cuando el punto público queda lejos

- Usa el consumidor más próximo que vea el efecto, aunque sea un test de integración más lento. Se ejecuta menos veces y sigue protegiendo.
- Si para observar hace falta una costura, como inyectar el reloj o el cliente de red, abrir esa costura es el primer paso del refactor, con su propia comprobación.
- Si solo se puede observar con datos reales o en un entorno que no tienes, detente y pide una muestra sintética o acceso a un entorno de pruebas.

## Señales para parar

| Señal | Qué hacer |
|---|---|
| Un test de caracterización cambia de resultado | Deshacer el último paso. Has cambiado el comportamiento |
| El paso obliga a tocar más de un puñado de ficheros a mano | Partirlo, o usar el cambio en paralelo |
| Aparece un fallo en el código original | Apuntarlo y seguir conservándolo. Se corrige después, aparte |
| El objetivo crece mientras trabajas | Cerrar lo que hay en verde y proponer el resto como trabajo nuevo |
| La base se pone roja por algo ajeno | Parar hasta aclararlo |
