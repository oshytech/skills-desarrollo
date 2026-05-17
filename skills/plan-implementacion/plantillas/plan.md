<!--
Plantilla de plan de implementación. Sustituye cada marcador <...>.
- Una fila por tarea, en orden de ejecución. Marca con «(nuevo)» los ficheros que todavía no existen.
- «Verificación» es un comando real del proyecto y el resultado que demuestra que la tarea está hecha.
- Lo que no hayas podido comprobar en el código va a «Por confirmar», no a la tabla como si fuera cierto.
- Borra este comentario al terminar.
-->
# Plan: <objetivo-en-una-frase>

- **Fuente de los criterios:** <spec-incidencia-o-conversacion>
- **Estado:** <pendiente-de-aprobacion-o-aprobado>

## Criterios que cubre

| ID | Criterio |
|---|---|
| CA-1 | <criterio-de-aceptacion> |
| CA-2 | <criterio-de-aceptacion> |

Fuera de alcance: <exclusiones>

## Riesgos

| Riesgo o supuesto | Comprobación | Si sale mal |
|---|---|---|
| <supuesto-que-puede-tumbar-el-plan> | <tarea-pequena-con-resultado-de-si-o-no> | <que-cambia-en-el-plan> |

## Tareas

| ID | Resultado | Criterios | Ficheros | Test | Verificación | Depende de |
|---|---|---|---|---|---|---|
| T-1 | <que-habra-cuando-termine> | <ids> | <rutas> | <caso-que-se-prueba> | `<comando>`: <resultado-esperado> | <ids-o-ninguna> |
| T-2 | <que-habra-cuando-termine> | <ids> | <rutas> | <caso-que-se-prueba> | `<comando>`: <resultado-esperado> | T-1 |

En paralelo: <tareas-que-no-comparten-ficheros-ni-dependen-entre-si>

## Cobertura

| Criterio | Tareas |
|---|---|
| CA-1 | <ids-de-tareas> |
| CA-2 | <ids-de-tareas> |

## Comprobación final

`<comando-de-la-suite-completa>` y <recorrido-manual-de-extremo-a-extremo-si-hace-falta>

## Por confirmar

- <ruta-comando-o-supuesto-sin-verificar>
- <pregunta-que-ha-salido-al-planificar>
