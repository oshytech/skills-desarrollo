<!--
Plantilla de plan de pruebas. Sustituye cada marcador <...> con lo que hayas visto en el proyecto.
- Impacto y probabilidad: alto, medio o bajo, con el motivo. Sin cifras inventadas.
- Estado actual: Cubierto, Parcial o Sin cubrir, con la ruta del test que lo respalda.
- Lo que no hayas podido leer o ejecutar se marca «no verificado».
- Borra este comentario al terminar.
-->
# Plan de pruebas: <alcance>

- **Motivo:** <que-duele-fallos-en-produccion-miedo-a-tocar-suite-lenta-intermitentes>
- **Fecha:** <fecha>
- **Fuentes consultadas:** <tests-configuracion-de-ci-historial>

## Niveles en este proyecto

| Nivel | Qué atraviesa aquí | Cómo se ejecuta | Cuántos hay | Duración |
|---|---|---|---|---|
| Unitario | <que-se-sustituye> | `<comando>` | <numero> | <duracion-o-no-verificado> |
| Integración | <que-se-arranca-de-verdad> | `<comando>` | <numero> | <duracion-o-no-verificado> |
| Extremo a extremo | <entorno-y-flujos> | `<comando>` | <numero> | <duracion-o-no-verificado> |

Tests desactivados: <numero-y-donde>. Cobertura medida por el proyecto: <dato-o-no-se-mide>.

## Plan por riesgo

| Prioridad | Riesgo | Impacto y probabilidad | Estado actual | Nivel | Test propuesto | Coste |
|---|---|---|---|---|---|---|
| 1 | <que-puede-fallar-y-que-efecto-tiene> | <impacto>, <probabilidad>: <motivo> | <estado>: <ruta-del-test-o-ninguno> | <nivel-mas-barato-que-lo-detecta> | <caso-concreto> | <bajo-medio-o-alto> |
| 2 | <que-puede-fallar-y-que-efecto-tiene> | <impacto>, <probabilidad>: <motivo> | <estado>: <ruta-del-test-o-ninguno> | <nivel-mas-barato-que-lo-detecta> | <caso-concreto> | <bajo-medio-o-alto> |

## Tests frágiles o lentos

| Test | Señal | Observado o sospechado | Causa probable | Propuesta |
|---|---|---|---|---|
| `<ruta-o-nombre>` | <reloj-orden-red-datos-compartidos-espera-fija> | <evidencia> | <causa> | <arreglo-o-borrado> |

## Primeras tres acciones

1. <accion-concreta-con-el-riesgo-que-cierra>
2. <accion-concreta-con-el-riesgo-que-cierra>
3. <accion-concreta-con-el-riesgo-que-cierra>

## Sin cubrir a propósito

| Qué | Por qué | Alternativa |
|---|---|---|
| <riesgo-o-zona> | <coste-frente-a-beneficio> | <comprobacion-manual-o-vigilancia> |

## Reglas para los cambios futuros

- <que-test-se-exige-a-cada-tipo-de-cambio-si-se-ha-pedido>
