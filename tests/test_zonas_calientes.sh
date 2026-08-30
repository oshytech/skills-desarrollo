#!/usr/bin/env bash
# Pruebas de skills/analisis-legacy/scripts/zonas-calientes.sh.
#
# Uso:
#   bash tests/test_zonas_calientes.sh
#
# Crea un repositorio git con un historial conocido en un directorio temporal que se
# borra al terminar. HOME se redirige a ese directorio. No necesita red.
set -euo pipefail

AQUI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT="$(cd "$AQUI/.." && pwd)/skills/analisis-legacy/scripts/zonas-calientes.sh"

TMP="$(mktemp -d "${TMPDIR:-/tmp}/prueba-zonas.XXXXXX")"
TMP="$(cd "$TMP" && pwd)"
trap 'rm -rf "$TMP"' EXIT
export HOME="$TMP/home"
export GIT_CONFIG_NOSYSTEM=1
export GIT_CEILING_DIRECTORIES="$TMP"
mkdir -p "$HOME"

PASAN=0
FALLAN=0
SALIDA=""
CODIGO=0

ok()  { PASAN=$((PASAN + 1)); printf 'ok     %s\n' "$1"; }
mal() { FALLAN=$((FALLAN + 1)); printf 'FALLA  %s\n' "$1"; }

comprobar() {
  local descripcion=$1
  shift
  if "$@" >/dev/null 2>&1; then ok "$descripcion"; else mal "$descripcion"; fi
}

ejecutar() {  # $1 = directorio; resto = argumentos del script
  local dir=$1
  shift
  set +e
  SALIDA="$(cd "$dir" && "$BASH" "$SCRIPT" "$@" 2>&1)"
  CODIGO=$?
  set -e
}

codigo_es()      { [ "$CODIGO" -eq "$1" ]; }
salida_dice()    { printf '%s\n' "$SALIDA" | grep -qF -- "$1"; }
salida_no_dice() { ! printf '%s\n' "$SALIDA" | grep -qF -- "$1"; }
# fila <commits> <autores> <fichero>: la tabla tiene exactamente esa fila.
fila()           { printf '%s\n' "$SALIDA" | grep -qE "^ +$1 +$2  $3\$"; }
filas()          { printf '%s\n' "$SALIDA" | grep -cE '^ +[0-9]+ +[0-9]+  ' || true; }
# antes <fichero-a> <fichero-b>: a aparece en una línea anterior a la de b.
antes() {
  printf '%s\n' "$SALIDA" | awk -v a="$1" -v b="$2" '
    index($0, a) && !la { la = NR }
    index($0, b) && !lb { lb = NR }
    END { exit !(la && lb && la < lb) }'
}

# cambio <autor> <mensaje> <fichero>: añade una línea al fichero y hace commit.
cambio() {
  mkdir -p "$(dirname "$3")"
  printf 'linea\n' >> "$3"
  git add -- "$3"
  git -c user.name="$1" -c user.email="$1.invalid" commit -q -m "$2"
}

REPO="$TMP/repo"
mkdir -p "$REPO"
(
  cd "$REPO"
  git init -q
  git config user.name prueba
  git config user.email prueba.invalid

  # Un commit de hace años, fuera de la ventana por defecto.
  mkdir -p src
  printf 'linea\n' > src/antiguo.txt
  git add src/antiguo.txt
  GIT_AUTHOR_DATE="2015-01-01T12:00:00" GIT_COMMITTER_DATE="2015-01-01T12:00:00" \
    git -c user.name=ana -c user.email=ana.invalid commit -q -m "feat: fichero antiguo"

  cambio ana  "feat: crea a"               src/a.txt
  cambio luis "fix: corrige a"             src/a.txt
  cambio ana  "refactor: ordena a"         src/a.txt
  cambio ana  "feat: crea b"               src/b.txt
  cambio ana  "Hotfix: arregla b"          src/b.txt
  cambio luis "docs: crea c"               docs/c.txt
  cambio ana  "docs: fichero con espacios" "docs/con espacio.md"
  cambio luis "feat: crea viejo"           src/viejo.txt
  git rm -q src/viejo.txt
  git -c user.name=luis -c user.email=luis.invalid commit -q -m "chore: borra viejo"
)
CABEZA="$(git -C "$REPO" rev-parse HEAD)"

# --- Ayuda y uso incorrecto ------------------------------------------------------
ejecutar "$REPO" --help
comprobar "--help termina con 0" codigo_es 0
comprobar "--help describe --arreglos" salida_dice "--arreglos"
ejecutar "$REPO" --no-existe
comprobar "una opción desconocida termina con 2" codigo_es 2
ejecutar "$REPO" --top 0
comprobar "--top 0 termina con 2" codigo_es 2
ejecutar "$REPO" --top muchos
comprobar "--top sin número termina con 2" codigo_es 2
ejecutar "$REPO" --top
comprobar "--top sin valor termina con 2" codigo_es 2
ejecutar "$REPO" --ruta no-existe
comprobar "una ruta que no existe termina con 2" codigo_es 2

mkdir -p "$TMP/sin-git"
ejecutar "$TMP/sin-git"
comprobar "fuera de un repositorio git termina con 2" codigo_es 2
comprobar "y lo explica" salida_dice "no está dentro de un repositorio git"

mkdir -p "$TMP/vacio"
(cd "$TMP/vacio" && git init -q)
ejecutar "$TMP/vacio"
comprobar "en un repositorio sin commits termina con 2" codigo_es 2

# --- Recuento por defecto --------------------------------------------------------
ejecutar "$REPO"
comprobar "sin opciones termina con 0" codigo_es 0
comprobar "cuenta 3 commits y 2 autores en src/a.txt" fila 3 2 'src/a\.txt'
comprobar "cuenta 2 commits y 1 autor en src/b.txt" fila 2 1 'src/b\.txt'
comprobar "cuenta 1 commit y 1 autor en docs/c.txt" fila 1 1 'docs/c\.txt'
comprobar "conserva los nombres con espacios" fila 1 1 'docs/con espacio\.md'
comprobar "ordena de más a menos commits" antes "src/a.txt" "src/b.txt"
comprobar "omite el fichero borrado" salida_no_dice "src/viejo.txt"
comprobar "avisa de los ficheros omitidos" salida_dice "Se han omitido 1 ficheros"
comprobar "deja fuera lo anterior a la ventana" salida_no_dice "src/antiguo.txt"
comprobar "muestra cuatro ficheros" test "$(filas)" -eq 4

# --- Opciones --------------------------------------------------------------------
ejecutar "$REPO" --todos
comprobar "--todos incluye el fichero borrado, con sus 2 commits" fila 2 1 'src/viejo\.txt'

ejecutar "$REPO" --desde "20 years ago"
comprobar "--desde amplía la ventana" fila 1 1 'src/antiguo\.txt'

ejecutar "$REPO" --top 1
comprobar "--top 1 muestra un solo fichero" test "$(filas)" -eq 1
comprobar "--top 1 muestra el que más cambia" fila 3 2 'src/a\.txt'

ejecutar "$REPO" --ruta docs
comprobar "--ruta limita el recuento al directorio" test "$(filas)" -eq 2
comprobar "--ruta muestra los ficheros de ese directorio" fila 1 1 'docs/c\.txt'

ejecutar "$REPO" --arreglos
comprobar "--arreglos cuenta el commit fix de src/a.txt" fila 1 1 'src/a\.txt'
comprobar "--arreglos reconoce Hotfix con mayúscula" fila 1 1 'src/b\.txt'
comprobar "--arreglos deja fuera lo que no es un arreglo" salida_no_dice "docs/c.txt"

ejecutar "$REPO/src"
comprobar "desde un subdirectorio cuenta solo lo que cuelga de él" salida_no_dice "docs/c.txt"
comprobar "y da las rutas desde la raíz del repositorio" fila 3 2 'src/a\.txt'

ejecutar "$REPO" --desde "2099-01-01"
comprobar "sin commits en la ventana termina con 0" codigo_es 0
comprobar "y dice que no hay commits" salida_dice "No hay commits que cumplan esas condiciones."

# --- Solo lectura ----------------------------------------------------------------
comprobar "no cambia el HEAD" test "$(git -C "$REPO" rev-parse HEAD)" = "$CABEZA"
comprobar "no deja cambios en el árbol de trabajo" test -z "$(git -C "$REPO" status --porcelain)"

printf '\nPruebas de zonas-calientes.sh: %d correctas, %d fallidas.\n' "$PASAN" "$FALLAN"
[ "$FALLAN" -eq 0 ]
