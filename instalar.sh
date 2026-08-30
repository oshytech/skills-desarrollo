#!/usr/bin/env bash
# Instala las skills de este pack en un proyecto o en tu usuario, para Claude Code,
# para Codex o para los dos.
#
# Uso:
#   bash instalar.sh --listar
#   bash instalar.sh --todas [opciones]
#   bash instalar.sh --skills a,b,c [opciones]
#   bash instalar.sh --desinstalar --todas [opciones]
#   bash instalar.sh --desinstalar --skills a,b,c [opciones]
#
# Opciones:
#   --listar                 Muestra las skills del pack y termina.
#   --todas                  Selecciona todas las skills del pack.
#   --skills a,b,c           Selecciona las skills indicadas, separadas por comas.
#   --destino proyecto|usuario
#                            proyecto (por defecto): el directorio desde el que ejecutas
#                            el script. usuario: tu directorio personal.
#   --herramienta claude|codex|ambas
#                            claude (por defecto): .claude/skills
#                            codex: .agents/skills
#                            ambas: las dos carpetas
#   --sin-evals              No copia la carpeta evals/ de cada skill.
#   --forzar                 Sustituye una skill que ya existe en el destino. Con
#                            --desinstalar, borra también las que no instaló este script.
#   --desinstalar            Borra del destino las skills seleccionadas.
#   --dry-run                Muestra lo que haría, sin cambiar nada.
#   -h, --help               Muestra esta ayuda.
#
# Lo que no hace: no sustituye una skill existente sin --forzar, no borra carpetas
# que no haya instalado él sin --forzar y no toca nada fuera de las carpetas de skills.
# Códigos de salida: 0 correcto, 1 fallo al copiar o borrar, 2 uso incorrecto.
set -euo pipefail

VERSION="1.0.0"
MARCA=".pack-oshytech"
RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ORIGEN="$RAIZ/skills"

ayuda() { sed -n '2,32p' "$0" | sed 's/^# \{0,1\}//'; }
uso_incorrecto() { printf 'instalar: %s\n' "$1" >&2; printf 'Usa --help para ver las opciones.\n' >&2; exit 2; }

# Nombres de las skills del pack, uno por línea.
disponibles() {
  local d
  for d in "$ORIGEN"/*/; do
    if [ -f "${d}SKILL.md" ]; then basename "$d"; fi
  done
}

# Primera frase de la descripción de una skill.
resumen() {
  local texto
  texto="$(sed -n 's/^description: //p' "$ORIGEN/$1/SKILL.md")"
  printf '%s.' "${texto%%. *}"
}

LISTAR=0
TODAS=0
SELECCION=""
HAY_SELECCION=0
DESTINO="proyecto"
HERRAMIENTA="claude"
SIN_EVALS=0
FORZAR=0
DESINSTALAR=0
SIMULAR=0

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) ayuda; exit 0 ;;
    --listar) LISTAR=1 ;;
    --todas) TODAS=1 ;;
    --skills) [ $# -ge 2 ] || uso_incorrecto "--skills necesita una lista de nombres separados por comas"
              SELECCION="$2"; HAY_SELECCION=1; shift ;;
    --skills=*) SELECCION="${1#*=}"; HAY_SELECCION=1 ;;
    --destino) [ $# -ge 2 ] || uso_incorrecto "--destino necesita un valor: proyecto o usuario"
               DESTINO="$2"; shift ;;
    --destino=*) DESTINO="${1#*=}" ;;
    --herramienta) [ $# -ge 2 ] || uso_incorrecto "--herramienta necesita un valor: claude, codex o ambas"
                   HERRAMIENTA="$2"; shift ;;
    --herramienta=*) HERRAMIENTA="${1#*=}" ;;
    --sin-evals) SIN_EVALS=1 ;;
    --forzar) FORZAR=1 ;;
    --desinstalar) DESINSTALAR=1 ;;
    --dry-run) SIMULAR=1 ;;
    *) uso_incorrecto "opción desconocida: $1" ;;
  esac
  shift
done

[ -d "$ORIGEN" ] || { printf 'instalar: no encuentro la carpeta skills/ junto al script (%s)\n' "$ORIGEN" >&2; exit 1; }
DISPONIBLES="$(disponibles)"
[ -n "$DISPONIBLES" ] || { printf 'instalar: la carpeta skills/ no contiene ninguna skill\n' >&2; exit 1; }

if [ "$LISTAR" -eq 1 ]; then
  total=0
  printf 'Skills del pack, versión %s:\n\n' "$VERSION"
  for nombre in $DISPONIBLES; do
    printf '  %-24s %s\n' "$nombre" "$(resumen "$nombre")"
    total=$((total + 1))
  done
  printf '\n%d skills. Instálalas con --todas o elige algunas con --skills a,b,c.\n' "$total"
  exit 0
fi

case "$DESTINO" in
  proyecto|usuario) ;;
  *) uso_incorrecto "--destino admite proyecto o usuario, no «${DESTINO}»" ;;
esac
case "$HERRAMIENTA" in
  claude) CARPETAS=".claude/skills" ;;
  codex) CARPETAS=".agents/skills" ;;
  ambas) CARPETAS=".claude/skills .agents/skills" ;;
  *) uso_incorrecto "--herramienta admite claude, codex o ambas, no «${HERRAMIENTA}»" ;;
esac

if [ "$TODAS" -eq 1 ] && [ "$HAY_SELECCION" -eq 1 ]; then
  uso_incorrecto "usa --todas o --skills, no las dos a la vez"
fi
if [ "$TODAS" -eq 0 ] && [ "$HAY_SELECCION" -eq 0 ]; then
  uso_incorrecto "indica qué skills con --todas o con --skills a,b,c (--listar las muestra)"
fi

# Se valida la lista completa antes de copiar o borrar nada.
SELECCIONADAS=""
if [ "$TODAS" -eq 1 ]; then
  SELECCIONADAS="$DISPONIBLES"
else
  ifs_anterior=$IFS
  IFS=','
  set -f
  for nombre in $SELECCION; do
    [ -n "$nombre" ] || continue
    if ! printf '%s' "$nombre" | grep -qE '^[a-z0-9]+(-[a-z0-9]+)*$'; then
      set +f; IFS=$ifs_anterior
      uso_incorrecto "«${nombre}» no es un nombre de skill válido"
    fi
    if [ ! -f "$ORIGEN/$nombre/SKILL.md" ]; then
      set +f; IFS=$ifs_anterior
      uso_incorrecto "el pack no tiene ninguna skill llamada «${nombre}» (--listar las muestra)"
    fi
    case " $SELECCIONADAS " in
      *" $nombre "*) ;;
      *) SELECCIONADAS="$SELECCIONADAS $nombre" ;;
    esac
  done
  set +f
  IFS=$ifs_anterior
  SELECCIONADAS="${SELECCIONADAS# }"
  [ -n "$SELECCIONADAS" ] || uso_incorrecto "--skills necesita al menos un nombre"
fi

if [ "$DESTINO" = "usuario" ]; then
  [ -n "${HOME:-}" ] && [ -d "$HOME" ] || { printf 'instalar: no encuentro tu directorio personal (HOME)\n' >&2; exit 1; }
  BASE="$HOME"
else
  BASE="$PWD"
  if [ "$(pwd -P)" = "$(cd "$RAIZ" && pwd -P)" ]; then
    if [ "$SIMULAR" -eq 1 ]; then
      printf 'Aviso: estás dentro de la carpeta del pack. Sin --dry-run, ejecuta el script desde la raíz de tu proyecto.\n'
    else
      printf 'instalar: estás dentro de la carpeta del pack, y el destino «proyecto» es el directorio actual.\n' >&2
      printf 'Ve a la raíz de tu proyecto y ejecuta el script desde allí, o usa --destino usuario.\n' >&2
      exit 2
    fi
  fi
fi

TMP_ACTUAL=""
limpiar() {
  if [ -n "$TMP_ACTUAL" ] && [ -e "$TMP_ACTUAL" ]; then rm -rf "$TMP_ACTUAL"; fi
  return 0
}
trap limpiar EXIT

HECHAS=0
OMITIDAS=0

instalar_una() {  # $1 = nombre de la skill, $2 = carpeta de skills de destino
  local nombre=$1 dir=$2 final="$2/$1" existe=0
  if [ -e "$final" ] || [ -L "$final" ]; then existe=1; fi

  if [ "$existe" -eq 1 ] && [ "$FORZAR" -eq 0 ]; then
    printf 'omitida     %s (ya existe; usa --forzar para sustituirla)\n' "$final"
    OMITIDAS=$((OMITIDAS + 1))
    return 0
  fi
  if [ "$SIMULAR" -eq 1 ]; then
    if [ "$existe" -eq 1 ]; then
      printf 'sustituiría %s\n' "$final"
    else
      printf 'instalaría  %s\n' "$final"
    fi
    HECHAS=$((HECHAS + 1))
    return 0
  fi

  mkdir -p "$dir"
  TMP_ACTUAL="$dir/.instalando-$nombre-$$"
  rm -rf "$TMP_ACTUAL"
  cp -R "$ORIGEN/$nombre" "$TMP_ACTUAL"
  if [ "$SIN_EVALS" -eq 1 ]; then rm -rf "$TMP_ACTUAL/evals"; fi
  find "$TMP_ACTUAL" -type f -name '*.sh' -exec chmod +x {} +
  printf 'skills-desarrollo %s\n' "$VERSION" > "$TMP_ACTUAL/$MARCA"
  if [ "$existe" -eq 1 ]; then
    rm -rf "$final"
    mv "$TMP_ACTUAL" "$final"
    printf 'sustituida  %s\n' "$final"
  else
    mv "$TMP_ACTUAL" "$final"
    printf 'instalada   %s\n' "$final"
  fi
  TMP_ACTUAL=""
  HECHAS=$((HECHAS + 1))
}

desinstalar_una() {  # $1 = nombre de la skill, $2 = carpeta de skills de destino
  local final="$2/$1"
  if [ ! -e "$final" ] && [ ! -L "$final" ]; then
    printf 'no está     %s\n' "$final"
    return 0
  fi
  if [ ! -f "$final/$MARCA" ] && [ "$FORZAR" -eq 0 ]; then
    printf 'conservada  %s (no la instaló este script; usa --forzar para borrarla)\n' "$final"
    OMITIDAS=$((OMITIDAS + 1))
    return 0
  fi
  if [ "$SIMULAR" -eq 1 ]; then
    printf 'borraría    %s\n' "$final"
  else
    rm -rf "$final"
    printf 'borrada     %s\n' "$final"
  fi
  HECHAS=$((HECHAS + 1))
}

if [ "$SIMULAR" -eq 1 ]; then
  printf 'Simulación: no se cambia nada.\n'
fi

for carpeta in $CARPETAS; do
  for nombre in $SELECCIONADAS; do
    if [ "$DESINSTALAR" -eq 1 ]; then
      desinstalar_una "$nombre" "$BASE/$carpeta"
    else
      instalar_una "$nombre" "$BASE/$carpeta"
    fi
  done
done

printf '\n'
if [ "$DESINSTALAR" -eq 1 ]; then
  if [ "$SIMULAR" -eq 1 ]; then
    printf 'Se borrarían %d carpetas. Conservadas: %d.\n' "$HECHAS" "$OMITIDAS"
  else
    printf 'Borradas: %d. Conservadas: %d.\n' "$HECHAS" "$OMITIDAS"
  fi
else
  if [ "$SIMULAR" -eq 1 ]; then
    printf 'Se instalarían %d. Omitidas porque ya existen: %d.\n' "$HECHAS" "$OMITIDAS"
  else
    printf 'Instaladas: %d. Omitidas porque ya existen: %d.\n' "$HECHAS" "$OMITIDAS"
    if [ "$HECHAS" -gt 0 ]; then
      printf 'Si el agente ya estaba abierto y no las ve, abre una sesión nueva.\n'
    fi
  fi
fi
