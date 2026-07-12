<!--
Plantilla de guía de operación. Sustituye cada marcador <...> por datos comprobados.
- Quien la siga puede tener prisa: frases cortas, un comando por paso, nada de explicaciones largas.
- Cada paso lleva su verificación y su vuelta atrás. Si no hay vuelta atrás, dilo en el paso.
- Los pasos que no se han podido ensayar se marcan como «Sin verificar» con el motivo.
- Escala a roles o canales, no a personas con nombre.
- Borra este comentario al terminar.
-->
# Operación: <nombre-de-la-operacion>

- **Última comprobación:** <fecha-y-entorno-donde-se-ensayo>
- **Versión cubierta:** <version-o-commit>

## Cuándo aplicarla

<alerta-o-sintoma-que-indica-que-toca-esta-guia>

No la apliques si <condicion-en-la-que-esta-guia-no-corresponde>.

## Antes de empezar

- **Permisos:** <accesos-necesarios>
- **Estado de partida:** <que-comprobar-y-con-que-comando>
- **Duración e impacto:** <cuanto-tarda-y-que-nota-el-usuario>

## Pasos

### 1. <accion>

```bash
<comando>
```

- **Verificación:** <que-mirar-para-saber-que-ha-funcionado>
- **Vuelta atrás:** <como-deshacer-este-paso>

### 2. <accion>

```bash
<comando>
```

- **Verificación:** <que-mirar-para-saber-que-ha-funcionado>
- **Vuelta atrás:** <como-deshacer-este-paso-o-punto-de-no-retorno>

## Cuándo parar

Detente y escala si ocurre cualquiera de estas cosas:

- <condicion-concreta-con-umbral-o-tiempo>
- <resultado-inesperado-en-una-verificacion>

## Comprobación final

```bash
<comando-que-confirma-el-estado-final>
```

Resultado esperado: <senal-de-que-todo-ha-quedado-bien>

## A quién escalar

<rol-o-canal>, con esta información: <datos-que-hay-que-aportar>

## Sin verificar

| Paso | Motivo |
|---|---|
| <numero-de-paso> | <por-que-no-se-pudo-ensayar> |
