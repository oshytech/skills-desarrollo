<!--
Plantilla del mapa de un sistema. Sustituye cada marcador <...> con lo que hayas visto.
- Etiqueta cada afirmación: Verificado (ejecutado o leído en el código), Documentado (lo dice la
  documentación, sin contrastar) o Inferido (deducción; di de qué).
- Rutas relativas a la raíz del repositorio. Sin datos reales ni secretos.
- Borra las secciones que no apliquen y este comentario al terminar.
-->
# Mapa de <nombre-del-sistema>

- **Encargo:** <para-que-se-quiere-el-mapa>
- **Alcance:** <repositorio-entero-o-zona-analizada>
- **Fecha y commit analizado:** <fecha-y-commit>

## Resumen

<que-es-el-sistema-tamano-edad-y-estado-en-pocas-lineas>

## Cómo se construye y se ejecuta

| Qué | Comando | Origen | Estado |
|---|---|---|---|
| Build | `<comando>` | <fichero-donde-se-encontro> | <verificado-o-documentado> |
| Tests | `<comando>` | <fichero-donde-se-encontro> | <verificado-o-documentado> |
| Arranque | `<comando>` | <fichero-donde-se-encontro> | <verificado-o-documentado> |

Requisitos: <versiones-de-lenguaje-herramientas-y-servicios>

## Puntos de entrada

| Tipo | Dónde se declara | Qué dispara |
|---|---|---|
| <http-comando-cola-tarea-programada> | `<ruta>` | <flujo-que-inicia> |

## Módulos y dependencias

| Módulo | Responsabilidad observada | Depende de | Lo usan |
|---|---|---|---|
| `<ruta>` | <que-hace> | <modulos-y-servicios> | <modulos> |

Dependencias externas: <bases-de-datos-servicios-y-librerias-clave-con-version>

Estado compartido y ciclos: <globales-caches-y-dependencias-circulares>

## Flujos seguidos

### <nombre-del-flujo>

1. <entrada> llega a `<ruta>:<funcion>`.
2. `<ruta>:<funcion>` <que-hace-con-el-dato> y llama a `<ruta>:<funcion>`.
3. Se guarda en <tabla-o-recurso> y se devuelve <salida>.

Huecos: <donde-se-pierde-el-rastro-y-que-lo-resolveria>

## Zonas calientes

Ventana: <periodo>. Commits en la ventana: <numero>. Limitaciones del dato: <historial-corto-renombrados-o-ninguna>

| Fichero | Commits | De ellos, arreglos | Tests que lo cubren |
|---|---|---|---|
| `<ruta>` | <numero> | <numero> | <ruta-del-test-o-ninguno> |

## Tests

| Nivel | Cuántos | Pasan | Duración | Qué cubren de los flujos seguidos |
|---|---|---|---|---|
| <unitario-integracion-o-extremo-a-extremo> | <numero> | <si-no-o-no-ejecutados> | <duracion> | <tramos> |

## Riesgos

| Riesgo | Evidencia | Impacto en el encargo | Etiqueta |
|---|---|---|---|
| <que-puede-salir-mal> | <ruta-dato-o-observacion> | <alto-medio-o-bajo-y-por-que> | <verificado-documentado-o-inferido> |

## Preguntas

- <lo-que-el-codigo-no-puede-contestar>. Puede responder: <rol>.

## Por dónde empezar

<primera-lectura-a-fondo-o-primer-test-que-conviene-escribir-y-por-que>
