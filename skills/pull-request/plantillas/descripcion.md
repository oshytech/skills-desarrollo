<!--
Plantilla de descripción de pull request. Sustituye cada marcador <...> por datos de la rama.
- Si el repositorio tiene su propia plantilla de PR, usa la suya y no esta.
- El título de la primera línea va en el campo de título de la plataforma, no en el cuerpo.
- Borra las secciones que no apliquen y este comentario antes de pegar.
-->
# <titulo-con-el-efecto-del-cambio>

## Qué cambia

- <efecto-visible-para-quien-usa-el-codigo-o-el-producto>
- <otro-efecto-si-lo-hay>

## Por qué

<problema-que-resuelve>

<alternativa-descartada-y-motivo-si-la-hubo>

Refs: <incidencia-o-ninguna>

## Cómo probarlo

1. <preparacion-con-datos-de-ejemplo>
2. Ejecuta:

   ```bash
   <comando-real>
   ```

3. Resultado esperado: <que-se-ve-cuando-funciona>
4. Caso límite: <situacion-y-resultado-esperado>

## Riesgos

- **Qué podría romperse:** <zona-o-consumidor-afectado>
- **Migraciones o configuración:** <cambios-necesarios-al-desplegar-o-ninguno>
- **Cómo se revierte:** <revertir-el-merge-o-pasos-adicionales>

## Notas para quien revisa

- Empieza por <fichero-o-commit>.
- Merece más atención: <decision-delicada>.
- Es mecánico: <renombrados-generados-o-formato>.

## Lista previa

- [ ] Tests: <resultado-observado-o-pendiente-con-motivo>
- [ ] Lint y formato: <resultado-observado-o-pendiente-con-motivo>
- [ ] Autorrevisión del diff: <hecha-y-que-se-encontro>
- [ ] Tamaño: <lineas-ficheros-y-si-conviene-dividir>
