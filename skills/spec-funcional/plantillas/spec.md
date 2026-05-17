<!--
Plantilla de especificación funcional. Sustituye cada marcador <...>.
- Estado: «Borrador» si alguna pregunta abierta afecta a un criterio; «Lista para planificar» si no.
- Los ejemplos usan datos ficticios. Cada criterio de aceptación apunta al ejemplo del que sale.
- Describe qué debe pasar, no cómo se implementa. Las restricciones técnicas reales van en «Restricciones».
- Borra las secciones vacías y este comentario al terminar.
-->
# <nombre-de-la-funcionalidad>

- **Estado:** <estado>
- **Fecha:** <fecha>
- **Origen:** <incidencia-conversacion-o-peticion>

## Problema

<quien-tiene-el-problema-y-en-que-situacion>

<que-hace-hoy-y-que-quiere-conseguir>

## Alcance

- <comportamiento-que-entra>
- <comportamiento-que-entra>

## Fuera de alcance

- <lo-que-alguien-podria-dar-por-incluido-y-no-entra>

## Comportamiento

<reglas-en-prosa-breve>

| Ejemplo | Situación de partida | Acción | Resultado |
|---|---|---|---|
| E-1 | <estado-inicial-con-datos-ficticios> | <lo-que-hace-el-actor> | <lo-que-ocurre> |
| E-2 | <estado-inicial-en-un-limite> | <lo-que-hace-el-actor> | <lo-que-ocurre> |

## Criterios de aceptación

| ID | Ejemplo | Dado | Cuando | Entonces |
|---|---|---|---|---|
| CA-1 | E-1 | <precondicion> | <accion> | <unico-resultado-observable> |
| CA-2 | E-2 | <precondicion> | <accion> | <unico-resultado-observable> |

## Casos límite

| Caso | Qué ocurre |
|---|---|
| <situacion-en-el-borde> | <decision-tomada-o-pregunta-abierta> |

## Restricciones

- <restriccion-real-de-plazo-compatibilidad-o-normativa>

## Supuestos

- <decision-tomada-sin-confirmar-y-por-que-es-razonable>

## Preguntas abiertas

| Pregunta | Quién puede responder | Qué bloquea |
|---|---|---|
| <pregunta-con-opciones-y-recomendacion> | <rol> | <criterio-o-seccion> |
