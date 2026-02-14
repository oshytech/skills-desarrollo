<!--
Plantilla del informe de revisión. Sustituye cada marcador <...> por datos del cambio revisado.
- Veredicto: «Listo para integrar», «Listo si se resuelven los importantes» o «No integrar todavía».
- Gravedad: Bloqueante, Importante o Menor.
- Repite la fila de hallazgos las veces que haga falta. Si no hay ninguno, sustituye la tabla por
  «Sin hallazgos comprobados» y conserva Alcance y Comprobaciones.
-->
# Revisión de <nombre-del-cambio>

## Alcance

- **Comparación:** `<base>...<punta>` (<numero-de-commits> commits, <numero-de-ficheros> ficheros).
- **Intención del cambio:** <que-pretende-y-que-no-deberia-alterar>
- **Sin revisar:** <partes-no-leidas-y-motivo>
- **Categorías sin superficie en este cambio:** <categorias-omitidas-y-motivo>

## Veredicto

<veredicto>. <motivo-en-una-frase>

## Hallazgos

| Gravedad | Fichero y línea | Escenario de fallo | Arreglo propuesto |
|---|---|---|---|
| <gravedad> | `<ruta>:<linea>` | <entrada-o-secuencia-concreta-y-efecto> | <cambio-minimo> |

## Preguntas

- <sospecha-sin-comprobar>. Para resolverla hace falta <codigo-entorno-o-dato-que-falta>.

## Comprobaciones

| Comando | Resultado |
|---|---|
| `<comando-ejecutado>` | <resultado-observado> |

No ejecutado: <que-no-se-pudo-ejecutar-y-motivo>
