#!/usr/bin/env bash
# Crea el fichero de un ADR nuevo: calcula el siguiente número, genera el nombre
# a partir del título y copia la plantilla con los datos rellenados.
#
# Uso:
#   nuevo-adr.sh [opciones] "Título de la decisión"
#
# Opciones:
#   -d, --dir <directorio>     Directorio de los ADR. Por defecto, el primero que exista de
#                              docs/adr, docs/decisiones, doc/adr, adr y
#                              docs/architecture/decisions; si no hay ninguno, docs/adr.
#   -e, --estado <estado>      Estado inicial. Por defecto, Propuesto.
#   -p, --plantilla <fichero>  Plantilla. Por defecto, plantillas/adr.md de esta skill.
#   -n, --dry-run              Dice qué fichero crearía y no escribe nada.
#   -h, --help                 Muestra esta ayuda.
#
# Se ejecuta desde la raíz del repositorio. No sobrescribe ficheros, no modifica
# otros ADR y no ejecuta git.
set -euo pipefail

ayuda() { sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//'; }
fallo() { echo "nuevo-adr: $1" >&2; exit 2; }

DIR=""
ESTADO="Propuesto"
PLANTILLA="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/plantillas/adr.md"
SIMULAR=0
TITULO=""

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) ayuda; exit 0 ;;
    -n|--dry-run) SIMULAR=1 ;;
    -d|--dir) [ $# -ge 2 ] || fallo "falta el valor de $1"; DIR="$2"; shift ;;
    -e|--estado) [ $# -ge 2 ] || fallo "falta el valor de $1"; ESTADO="$2"; shift ;;
    -p|--plantilla) [ $# -ge 2 ] || fallo "falta el valor de $1"; PLANTILLA="$2"; shift ;;
    --) shift; [ $# -gt 0 ] && TITULO="$*"; break ;;
    -*) fallo "opción desconocida: $1 (usa --help)" ;;
    *) [ -z "$TITULO" ] || fallo "solo se admite un título; ponlo entre comillas"; TITULO="$1" ;;
  esac
  shift
done

[ -n "$TITULO" ] || fallo "falta el título de la decisión (usa --help)"
[ -f "$PLANTILLA" ] || fallo "no existe la plantilla $PLANTILLA"

if [ -z "$DIR" ]; then
  DIR="docs/adr"
  for candidato in docs/adr docs/decisiones doc/adr adr docs/architecture/decisions; do
    if [ -d "$candidato" ]; then DIR="$candidato"; break; fi
  done
fi
DIR="${DIR%/}"

# Siguiente número: el mayor que exista más uno, con la misma cantidad de dígitos.
mayor=0
ancho=4
if [ -d "$DIR" ]; then
  for f in "$DIR"/[0-9]*-*.md; do
    [ -e "$f" ] || continue
    prefijo="$(basename "$f")"
    prefijo="${prefijo%%-*}"
    case "$prefijo" in *[!0-9]*) continue ;; esac
    n=$((10#$prefijo))
    if [ "$n" -gt "$mayor" ]; then mayor=$n; ancho=${#prefijo}; fi
  done
fi
NUMERO="$(printf "%0${ancho}d" $((mayor + 1)))"

# Nombre de fichero: minúsculas, sin tildes y con guiones.
SLUG="$(printf '%s' "$TITULO" \
  | sed -e 's/á/a/g' -e 's/é/e/g' -e 's/í/i/g' -e 's/ó/o/g' -e 's/ú/u/g' -e 's/ü/u/g' -e 's/ñ/n/g' \
        -e 's/Á/a/g' -e 's/É/e/g' -e 's/Í/i/g' -e 's/Ó/o/g' -e 's/Ú/u/g' -e 's/Ü/u/g' -e 's/Ñ/n/g' \
  | LC_ALL=C tr '[:upper:]' '[:lower:]' \
  | LC_ALL=C sed -e 's/[^a-z0-9]\{1,\}/-/g' -e 's/^-//' -e 's/-$//' \
  | cut -c1-60 | sed -e 's/-$//')"
[ -n "$SLUG" ] || fallo "el título no contiene letras ni números"

DESTINO="$DIR/$NUMERO-$SLUG.md"
FECHA="$(date +%Y-%m-%d)"

[ ! -e "$DESTINO" ] || fallo "ya existe $DESTINO; no se sobrescribe"

if [ "$SIMULAR" -eq 1 ]; then
  echo "Simulación: no se escribe nada."
  [ -d "$DIR" ] || echo "Crearía el directorio $DIR"
  echo "Crearía $DESTINO"
  echo "  Título: $NUMERO. $TITULO"
  echo "  Estado: $ESTADO"
  echo "  Fecha:  $FECHA"
  exit 0
fi

# Sustitución literal de un marcador en la entrada estándar.
sustituir() {
  MARCA="$1" VALOR="$2" awk '
    BEGIN { m = ENVIRON["MARCA"]; v = ENVIRON["VALOR"] }
    {
      salida = ""
      while ((i = index($0, m)) > 0) {
        salida = salida substr($0, 1, i - 1) v
        $0 = substr($0, i + length(m))
      }
      print salida $0
    }'
}

if [ ! -d "$DIR" ]; then
  mkdir -p "$DIR"
  echo "Creado el directorio $DIR"
fi

sustituir '<numero>' "$NUMERO" < "$PLANTILLA" \
  | sustituir '<titulo>' "$TITULO" \
  | sustituir '<estado>' "$ESTADO" \
  | sustituir '<fecha>' "$FECHA" > "$DESTINO"

echo "Creado $DESTINO"
echo "Rellena los marcadores <...> que quedan y borra el comentario inicial."
