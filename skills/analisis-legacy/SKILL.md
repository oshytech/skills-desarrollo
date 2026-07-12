---
name: analisis-legacy
description: Levanta el mapa de un código desconocido antes de modificarlo, con puntos de entrada, módulos, flujos de datos, dependencias, zonas calientes según el historial de git, tests existentes y cómo se construye y ejecuta. Entrega un mapa del sistema con evidencias, riesgos y preguntas; no modifica el código. Úsala cuando el usuario pida «explícame cómo está montado este proyecto», «acabo de heredar este repo», «¿por dónde empiezo a entender esto?», «analiza este legacy», «map this codebase» o «how does this system work?». No la uses para investigar un fallo concreto, para revisar un cambio ni para reestructurar el código.
argument-hint: "[ruta-o-modulo]"
---

# Análisis de código heredado

## Cuándo usarla

Cuando hay que trabajar en un código que no se conoce: un repositorio heredado, el proyecto de otro equipo, un módulo sin dueño, o una zona que nadie recuerda antes de un cambio grande.

Se trabaja en modo de solo lectura. El código analizado no se modifica.

No la uses en estos casos:

- **Un fallo concreto.** Se parte del síntoma, no del mapa.
- **Revisar un cambio** o **reestructurar el código.** Son trabajos distintos, que pueden venir después.
- **Una pregunta puntual,** como qué hace una función. Se responde leyendo esa función, sin levantar el mapa entero.

## Procedimiento

1. **Acota el encargo.**
   Pregunta qué se quiere hacer después con el sistema: mantenerlo, añadirle algo, migrarlo o evaluarlo. Eso decide dónde profundizar.
   Si la invocación trae una ruta o un módulo, el mapa se centra ahí y el resto se trata como contexto. En un repositorio grande, acuerda el alcance antes de leer: una vista general de todo y un detalle de una zona.

2. **Reconoce el terreno sin leer código todavía.**
   Estructura de directorios a dos niveles, lenguajes, manifiestos y ficheros de build, README, `AGENTS.md`, `CLAUDE.md`, documentación, integración continua, contenedores y configuración de despliegue. Fechas del primer y del último commit y ritmo reciente.
   Lo que dice la documentación se apunta como «documentado», pendiente de contrastar.

3. **Averigua cómo se construye y se ejecuta.**
   Los comandos de build, tests y arranque se toman de la integración continua y de los scripts, que es lo que se ejecuta de verdad, antes que del README. Anota las versiones de lenguaje y de herramientas que exige, y los servicios que necesita.
   Intenta construir y pasar los tests si es seguro: sin credenciales reales, sin conectar con servicios de verdad y sin instalar nada fuera del proyecto.
   «Verificado» es solo lo que has ejecutado. Haber encontrado el comando es «documentado».
   Avanza cuando sepas con qué comando se pasan los tests y si pasan.

4. **Localiza los puntos de entrada.**
   Todo lo que hace que el código se ejecute: rutas HTTP, comandos, consumidores de colas o eventos, tareas programadas, migraciones y scripts de operación.
   Sal de la configuración y del código de arranque, no de los nombres de las carpetas.

5. **Delimita módulos y dependencias.**
   - Módulos por la responsabilidad que les ves, y dirección de las dependencias: quién importa a quién.
   - Dependencias externas: bases de datos y tablas principales, servicios, y las librerías clave con su versión, sobre todo las muy antiguas.
   - Estado compartido: variables globales, cachés, objetos únicos.
   - Ciclos entre módulos y módulos de los que depende todo lo demás.

   No deduzcas una frontera del nombre de una carpeta. Compruébala con los imports.

6. **Sigue uno o dos flujos de extremo a extremo.**
   El más representativo del negocio y, si lo hay, el que toca el encargo. Desde la entrada hasta la persistencia y la salida, apuntando fichero y función en cada salto. Esto es lo que convierte una lista de carpetas en comprensión.
   Donde se pierda el rastro (configuración ausente, código generado, una llamada dinámica), márcalo como hueco y di qué lo resolvería.
   Avanza cuando puedas contar el flujo de principio a fin citando ficheros.

7. **Cruza con el historial.**
   El script `scripts/zonas-calientes.sh` de esta skill lista los ficheros con más commits en una ventana de tiempo:

   ```bash
   bash <carpeta-de-esta-skill>/scripts/zonas-calientes.sh --desde "12 months ago" --top 20
   ```

   Con `--arreglos` cuenta solo los commits cuyo mensaje empieza por `fix`, `hotfix` o `revert`.
   Lee el resultado con cuidado. Cambiar mucho no es estar mal hecho. La señal de riesgo es la suma: cambia mucho, es complejo y tiene pocos tests.
   El recuento engaña con historiales cortos, con commits fusionados en uno, con ficheros renombrados y con cambios masivos de formato. Si se da alguno de esos casos, dilo.

8. **Evalúa los tests.**
   Qué hay, de qué nivel, si pasan y cuánto tardan. Qué tramos de los flujos del paso 6 cubren y cuáles no. Las zonas calientes sin tests encabezan la lista de riesgos.

9. **Redacta el mapa, los riesgos y las preguntas.**
   Usa `plantillas/mapa-del-sistema.md`. Cada afirmación lleva una de tres etiquetas:
   - **Verificado:** lo has ejecutado o lo has leído en el código.
   - **Documentado:** lo dice la documentación y no lo has contrastado.
   - **Inferido:** lo deduces, y dices de qué.

   Los riesgos se ordenan por lo que afectan al encargo del paso 1. Las preguntas son lo que el código no puede contestar: por qué se hizo así, quién lo usa, qué no se puede romper.
   Termina con una recomendación de por dónde empezar: la primera lectura a fondo o el primer test que convendría escribir.

## Qué entregas

El mapa, en la conversación salvo que pidan un fichero, con estas secciones:

1. **Resumen.** Qué es el sistema, tamaño, edad y estado, en diez líneas como mucho.
2. **Cómo se construye y se ejecuta.** Comandos, requisitos y qué se ha verificado.
3. **Puntos de entrada.**
4. **Módulos y dependencias.**
5. **Flujos seguidos,** paso a paso, con fichero y función.
6. **Zonas calientes,** con la ventana usada y las limitaciones del dato.
7. **Tests.**
8. **Riesgos,** cada uno con su evidencia y su impacto.
9. **Preguntas** para quien conozca el sistema.
10. **Por dónde empezar.**

Las rutas se citan relativas a la raíz del repositorio. Lo que no se ha podido leer o ejecutar se dice.

## Errores frecuentes

- **Dibujar el sistema que describe el README** sin contrastarlo con el código. La documentación de un sistema heredado suele describir una versión anterior.
- **Describir carpeta por carpeta** sin seguir ningún flujo. Sale un inventario, no un mapa.
- **Presentar inferencias como hechos.** Quien lea el mapa tomará decisiones con él.
- **Escribir «arranque verificado»** por haber encontrado el comando.
- **Confundir cambiar mucho con tener fallos.**
- **Ejecutar algo que toca servicios reales** o que modifica datos para «ver qué hace».
- **Ponerse a arreglar o a ordenar** lo que se va encontrando. Se apunta como riesgo y se sigue.
- **Querer entenderlo todo.** El mapa llega hasta donde lo pide el encargo, y los huecos se declaran.

## Ficheros de apoyo

- [Plantilla del mapa del sistema](plantillas/mapa-del-sistema.md)
- [Script que lista los ficheros con más cambios según git](scripts/zonas-calientes.sh)
