#!/usr/bin/env bash
# Lista los ficheros con más commits en una ventana del historial de git.
# Sirve para saber dónde se concentra el cambio en un código que no conoces.
#
# Uso:
#   zonas-calientes.sh [opciones]
#
# Opciones:
#   -d, --desde <fecha>   Inicio de la ventana, en el formato de 'git log --since'.
#                         Por defecto, "12 months ago".
#   -n, --top <numero>    Cuántos ficheros mostrar. Por defecto, 20.
#   -r, --ruta <ruta>     Limita el recuento a un directorio. Por defecto, el actual.
#   -a, --arreglos        Cuenta solo los commits cuyo mensaje empieza por fix, hotfix o revert.
#       --todos           Incluye los ficheros que ya no existen. Por defecto se omiten.
#   -h, --help            Muestra esta ayuda.
#
# Salida: una línea por fichero con el número de commits, el número de autores
# distintos y la ruta. Solo lee el historial: no modifica nada.
set -euo pipefail

ayuda() { sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//'; }
fallo() { echo "zonas-calientes: $1" >&2; exit 2; }

DESDE="12 months ago"
TOP=20
RUTA="."
ARREGLOS=0
TODOS=0

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) ayuda; exit 0 ;;
    -d|--desde) [ $# -ge 2 ] || fallo "falta el valor de $1"; DESDE="$2"; shift ;;
    -n|--top) [ $# -ge 2 ] || fallo "falta el valor de $1"; TOP="$2"; shift ;;
    -r|--ruta) [ $# -ge 2 ] || fallo "falta el valor de $1"; RUTA="$2"; shift ;;
    -a|--arreglos) ARREGLOS=1 ;;
    --todos) TODOS=1 ;;
    *) fallo "opción desconocida: $1 (usa --help)" ;;
  esac
  shift
done

case "$TOP" in ''|*[!0-9]*) fallo "--top necesita un número entero" ;; esac
[ "$TOP" -gt 0 ] || fallo "--top tiene que ser mayor que cero"

RAIZ="$(git rev-parse --show-toplevel 2>/dev/null)" || fallo "este directorio no está dentro de un repositorio git"
git rev-parse --verify -q HEAD >/dev/null || fallo "el repositorio todavía no tiene commits"
[ -e "$RUTA" ] || fallo "no existe la ruta $RUTA"

historial() {
  if [ "$ARREGLOS" -eq 1 ]; then
    git log --since="$DESDE" --no-merges --name-only --pretty=format:'@@%an' \
      -i -E --grep='^(fix|hotfix|revert)' -- "$RUTA"
  else
    git log --since="$DESDE" --no-merges --name-only --pretty=format:'@@%an' -- "$RUTA"
  fi
}

TAB="$(printf '\t')"
TMP="$(mktemp "${TMPDIR:-/tmp}/zonas.XXXXXX")"
trap 'rm -f "$TMP"' EXIT

# Commits y autores distintos por fichero. Las rutas salen relativas a la raíz del repositorio.
historial | awk -v tab="$TAB" '
  /^@@/ { autor = substr($0, 3); commits++; next }
  NF == 0 { next }
  {
    cuenta[$0]++
    if (!(($0, autor) in visto)) { visto[$0, autor] = 1; autores[$0]++ }
  }
  END { for (f in cuenta) print cuenta[f] tab autores[f] tab f }
' | sort -t "$TAB" -k1,1nr -k3,3 > "$TMP"

TITULO="Ficheros con más commits desde \"$DESDE\""
[ "$ARREGLOS" -eq 1 ] && TITULO="$TITULO (solo arreglos)"
echo "$TITULO"
echo "Ruta analizada: $RUTA"
echo

mostrados=0
omitidos=0
while IFS="$TAB" read -r commits autores fichero; do
  [ -n "$fichero" ] || continue
  if [ "$TODOS" -eq 0 ] && [ ! -e "$RAIZ/$fichero" ]; then
    omitidos=$((omitidos + 1))
    continue
  fi
  if [ "$mostrados" -eq 0 ]; then
    printf '%7s  %7s  %s\n' "commits" "autores" "fichero"
  fi
  if [ "$mostrados" -lt "$TOP" ]; then
    printf '%7s  %7s  %s\n' "$commits" "$autores" "$fichero"
    mostrados=$((mostrados + 1))
  fi
done < "$TMP"

if [ "$mostrados" -eq 0 ]; then
  echo "No hay commits que cumplan esas condiciones."
fi
if [ "$omitidos" -gt 0 ]; then
  echo
  echo "Se han omitido $omitidos ficheros que ya no existen (usa --todos para verlos)."
fi
