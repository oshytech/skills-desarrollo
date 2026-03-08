<!--
Plantilla del informe de fallo. Sustituye cada marcador <...> por lo que hayas observado.
- Estado: «Causa demostrada y arreglada», «Causa demostrada, sin arreglar» o «Causa no demostrada».
- Si la causa no está demostrada, deja «Arreglo» sin rellenar y completa «Para continuar».
- Añade una fila por experimento, también por los que descartaron una hipótesis.
- No pegues datos reales ni secretos: usa identificadores o ejemplos sintéticos.
-->
# Fallo: <sintoma-en-una-frase>

**Estado:** <estado>

## Síntoma

- **Esperado:** <comportamiento-esperado>
- **Observado:** <comportamiento-real-y-mensaje-de-error-literal>
- **Dónde:** <entorno-version-y-commit>
- **Desde cuándo:** <fecha-o-cambio-a-partir-del-cual-ocurre>
- **Fuente:** <observado-en-esta-sesion-o-contado-por-quien>

## Reproducción

```bash
<comando-o-pasos-que-provocan-el-fallo>
```

Frecuencia: <siempre-o-n-de-m-ejecuciones>. Caso de control que no falla: <caso-de-control>.

## Experimentos

| N.º | Hipótesis | Predicción si es cierta | Cambio hecho | Resultado | Conclusión |
|---|---|---|---|---|---|
| 1 | <hipotesis> | <que-se-observaria> | <unica-variable-cambiada> | <que-se-observo> | <confirmada-o-descartada> |

## Causa raíz

<explicacion-de-la-causa>

Evidencia: <como-se-enciende-y-se-apaga-el-fallo>

## Arreglo y test de regresión

- **Cambio:** <que-se-cambio-y-en-que-fichero>
- **Test:** `<nombre-del-test>`
- **Antes del arreglo:** <salida-del-test-en-rojo>
- **Después del arreglo:** <salida-del-test-y-de-los-tests-de-la-zona>

## Código hermano

Patrón buscado: <patron>. Sitios revisados: <rutas>. Resultado: <mismo-fallo-encontrado-o-no>.

## Para continuar

<dato-traza-o-acceso-que-hace-falta-si-la-causa-no-esta-demostrada>
