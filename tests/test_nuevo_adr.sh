#!/usr/bin/env bash
# Pruebas de skills/adr/scripts/nuevo-adr.sh.
#
# Uso:
#   bash tests/test_nuevo_adr.sh
#
# Cada caso crea un repositorio git en un directorio temporal que se borra al terminar.
# HOME se redirige a ese directorio. No necesita red.
set -euo pipefail

AQUI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT="$(cd "$AQUI/.." && pwd)/skills/adr/scripts/nuevo-adr.sh"

TMP="$(mktemp -d "${TMPDIR:-/tmp}/prueba-adr.XXXXXX")"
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

codigo_es()   { [ "$CODIGO" -eq "$1" ]; }
salida_dice() { printf '%s\n' "$SALIDA" | grep -qF -- "$1"; }
no_existe()   { [ ! -e "$1" ]; }
no_contiene() { ! grep -qF -- "$1" "$2"; }

repositorio() {  # crea un repositorio con un commit y escribe su ruta
  local dir="$TMP/$1"
  mkdir -p "$dir"
  (
    cd "$dir"
    git init -q
    git config user.name prueba
    git config user.email prueba.invalid
    printf 'Proyecto de prueba\n' > README.md
    git add README.md
    git commit -q -m "chore: inicio"
  )
  printf '%s' "$dir"
}

# --- Ayuda y uso incorrecto ------------------------------------------------------
R="$(repositorio uso)"
ejecutar "$R" --help
comprobar "--help termina con 0" codigo_es 0
comprobar "--help describe --dry-run" salida_dice "--dry-run"
ejecutar "$R"
comprobar "sin título termina con 2" codigo_es 2
ejecutar "$R" --no-existe "Un título"
comprobar "una opción desconocida termina con 2" codigo_es 2
ejecutar "$R" "Un título" "Otro título"
comprobar "dos títulos terminan con 2" codigo_es 2
ejecutar "$R" "???"
comprobar "un título sin letras ni números termina con 2" codigo_es 2
ejecutar "$R" --plantilla no-existe.md "Un título"
comprobar "una plantilla que no existe termina con 2" codigo_es 2
ejecutar "$R" --dir
comprobar "--dir sin valor termina con 2" codigo_es 2
comprobar "el uso incorrecto no crea docs/" no_existe "$R/docs"

# --- Simulación ------------------------------------------------------------------
ejecutar "$R" --dry-run "Guardar las sesiones en Redis"
comprobar "--dry-run termina con 0" codigo_es 0
comprobar "--dry-run dice qué fichero crearía" salida_dice "docs/adr/0001-guardar-las-sesiones-en-redis.md"
comprobar "--dry-run no crea nada" no_existe "$R/docs"

# --- Primer ADR ------------------------------------------------------------------
ejecutar "$R" "Guardar las sesiones en Redis"
ADR="$R/docs/adr/0001-guardar-las-sesiones-en-redis.md"
comprobar "crea el primer ADR con el número 0001" test -f "$ADR"
comprobar "escribe el título con su número" grep -q '^# 0001\. Guardar las sesiones en Redis$' "$ADR"
comprobar "el estado inicial es Propuesto" grep -q 'Propuesto' "$ADR"
comprobar "escribe la fecha de hoy" grep -q "$(date +%Y-%m-%d)" "$ADR"
comprobar "no deja el marcador del número" no_contiene '<numero>' "$ADR"
comprobar "no deja el marcador del título" no_contiene '<titulo>' "$ADR"
comprobar "no deja el marcador del estado" no_contiene '<estado>' "$ADR"
comprobar "no deja el marcador de la fecha" no_contiene '<fecha>' "$ADR"

ejecutar "$R" --estado Aceptado "Publicar eventos de pedido"
ADR="$R/docs/adr/0002-publicar-eventos-de-pedido.md"
comprobar "el segundo ADR recibe el número 0002" test -f "$ADR"
comprobar "--estado fija el estado inicial" grep -q 'Aceptado' "$ADR"

comprobar "no añade nada al índice de git" git -C "$R" diff --cached --quiet
comprobar "no crea commits" test "$(git -C "$R" rev-list --count HEAD)" -eq 1

# --- Numeración ------------------------------------------------------------------
R="$(repositorio numeracion)"
mkdir -p "$R/docs/adr"
printf 'x\n' > "$R/docs/adr/0008-uno.md"
printf 'x\n' > "$R/docs/adr/0009-dos.md"
printf 'x\n' > "$R/docs/adr/README.md"
printf 'x\n' > "$R/docs/adr/0042-notas.txt"
ejecutar "$R" "Tercera decisión"
comprobar "después de 0008 y 0009 viene 0010" test -f "$R/docs/adr/0010-tercera-decision.md"
comprobar "no toca los ADR que ya existían" test "$(cat "$R/docs/adr/0009-dos.md")" = "x"

mkdir -p "$R/decisiones"
printf 'x\n' > "$R/decisiones/001-uno.md"
printf 'x\n' > "$R/decisiones/002-dos.md"
ejecutar "$R" --dir decisiones/ "Otra más"
comprobar "--dir elige el directorio y respeta el ancho de tres dígitos" test -f "$R/decisiones/003-otra-mas.md"

# --- Detección del directorio ----------------------------------------------------
R="$(repositorio deteccion)"
mkdir -p "$R/docs/decisiones"
ejecutar "$R" "Elegir base de datos"
comprobar "usa docs/decisiones si es el directorio que existe" test -f "$R/docs/decisiones/0001-elegir-base-de-datos.md"
comprobar "y no crea docs/adr" no_existe "$R/docs/adr"

# --- Títulos con tildes y símbolos -----------------------------------------------
R="$(repositorio titulos)"
ejecutar "$R" "¿Dónde va el caché? Opción A/B & más"
ADR="$R/docs/adr/0001-donde-va-el-cache-opcion-a-b-mas.md"
comprobar "el nombre del fichero va sin tildes ni símbolos" test -f "$ADR"
comprobar "el título se conserva tal cual dentro del fichero" grep -qF '¿Dónde va el caché? Opción A/B & más' "$ADR"

ejecutar "$R" 'Rutas con \ y con $HOME'
ADR="$R/docs/adr/0002-rutas-con-y-con-home.md"
comprobar "admite barras invertidas y dólares en el título" test -f "$ADR"
comprobar "y no los interpreta" grep -qF 'Rutas con \ y con $HOME' "$ADR"

# --- Plantilla propia ------------------------------------------------------------
printf '<!-- plantilla del equipo -->\nADR <numero>: <titulo> (<estado>)\n' > "$R/plantilla.md"
ejecutar "$R" --plantilla plantilla.md "Usar plantilla propia"
comprobar "--plantilla usa la plantilla indicada" grep -q '^ADR 0003: Usar plantilla propia (Propuesto)$' "$R/docs/adr/0003-usar-plantilla-propia.md"

printf '\nPruebas de nuevo-adr.sh: %d correctas, %d fallidas.\n' "$PASAN" "$FALLAN"
[ "$FALLAN" -eq 0 ]
