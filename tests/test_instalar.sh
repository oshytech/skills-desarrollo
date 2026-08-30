#!/usr/bin/env bash
# Pruebas de instalar.sh.
#
# Uso:
#   bash tests/test_instalar.sh
#
# Todo ocurre en un directorio temporal que se borra al terminar. HOME se redirige a ese
# directorio, así que la prueba no toca tu usuario ni ningún proyecto. No necesita red.
set -euo pipefail

AQUI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACK="$(cd "$AQUI/.." && pwd)"
INSTALAR="$PACK/instalar.sh"

TMP="$(mktemp -d "${TMPDIR:-/tmp}/prueba-instalar.XXXXXX")"
TMP="$(cd "$TMP" && pwd)"
trap 'rm -rf "$TMP"' EXIT
export HOME="$TMP/home"
mkdir -p "$HOME"

PASAN=0
FALLAN=0
SALIDA=""
CODIGO=0

ok()  { PASAN=$((PASAN + 1)); printf 'ok     %s\n' "$1"; }
mal() { FALLAN=$((FALLAN + 1)); printf 'FALLA  %s\n' "$1"; }

# comprobar "descripción" comando [argumentos]: pasa si el comando termina con 0.
comprobar() {
  local descripcion=$1
  shift
  if "$@" >/dev/null 2>&1; then ok "$descripcion"; else mal "$descripcion"; fi
}

# ejecutar <directorio> [argumentos]: lanza el instalador desde ese directorio.
ejecutar() {
  local dir=$1
  shift
  set +e
  SALIDA="$(cd "$dir" && "$BASH" "$INSTALAR" "$@" 2>&1)"
  CODIGO=$?
  set -e
}

codigo_es()   { [ "$CODIGO" -eq "$1" ]; }
salida_dice() { printf '%s\n' "$SALIDA" | grep -qF -- "$1"; }
no_existe()   { [ ! -e "$1" ] && [ ! -L "$1" ]; }
esta_vacio()  { [ -z "$(ls -A "$1")" ]; }
cuenta_dirs() { find "$1" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' '; }

proyecto() {  # crea un proyecto vacío y escribe su ruta
  local dir="$TMP/$1"
  mkdir -p "$dir"
  printf '%s' "$dir"
}

TOTAL_PACK="$(cuenta_dirs "$PACK/skills")"

# --- Ayuda y listado -------------------------------------------------------------
P="$(proyecto ayuda)"
ejecutar "$P" --help
comprobar "--help termina con 0" codigo_es 0
comprobar "--help describe --desinstalar" salida_dice "--desinstalar"
comprobar "--help no deja ficheros" esta_vacio "$P"

ejecutar "$P" --listar
comprobar "--listar termina con 0" codigo_es 0
comprobar "--listar muestra una skill del pack" salida_dice "depuracion-sistematica"
comprobar "--listar dice cuántas hay" salida_dice "$TOTAL_PACK skills"
comprobar "--listar no deja ficheros" esta_vacio "$P"

# --- Uso incorrecto --------------------------------------------------------------
P="$(proyecto uso)"
ejecutar "$P"
comprobar "sin --todas ni --skills termina con 2" codigo_es 2
ejecutar "$P" --no-existe
comprobar "una opción desconocida termina con 2" codigo_es 2
ejecutar "$P" --todas --skills adr
comprobar "--todas y --skills juntas terminan con 2" codigo_es 2
ejecutar "$P" --skills
comprobar "--skills sin valor termina con 2" codigo_es 2
ejecutar "$P" --todas --destino servidor
comprobar "un --destino desconocido termina con 2" codigo_es 2
ejecutar "$P" --todas --herramienta otra
comprobar "una --herramienta desconocida termina con 2" codigo_es 2
ejecutar "$P" --skills ../adr
comprobar "un nombre con ../ termina con 2" codigo_es 2
ejecutar "$P" --skills no-existe
comprobar "una skill que no es del pack termina con 2" codigo_es 2
ejecutar "$P" --skills adr,no-existe
comprobar "una lista con un nombre malo termina con 2" codigo_es 2
comprobar "y no instala los nombres buenos de esa lista" no_existe "$P/.claude"
ejecutar "$P" --desinstalar
comprobar "--desinstalar sin selección termina con 2" codigo_es 2
comprobar "el uso incorrecto no deja ficheros" esta_vacio "$P"

# --- Instalación por defecto: proyecto y Claude Code -----------------------------
P="$(proyecto defecto)"
ejecutar "$P" --skills adr,tdd
comprobar "--skills a,b termina con 0" codigo_es 0
comprobar "instala adr en .claude/skills del proyecto" test -f "$P/.claude/skills/adr/SKILL.md"
comprobar "instala tdd en .claude/skills del proyecto" test -f "$P/.claude/skills/tdd/SKILL.md"
comprobar "instala solo las dos pedidas" test "$(cuenta_dirs "$P/.claude/skills")" -eq 2
comprobar "copia los ficheros de apoyo" test -f "$P/.claude/skills/adr/plantillas/adr.md"
comprobar "copia los evals" test -f "$P/.claude/skills/adr/evals/evals.json"
comprobar "deja ejecutable el script de la skill" test -x "$P/.claude/skills/adr/scripts/nuevo-adr.sh"
comprobar "deja la marca de instalación" test -f "$P/.claude/skills/adr/.pack-oshytech"
comprobar "no crea .agents por defecto" no_existe "$P/.agents"
comprobar "no toca el directorio personal" esta_vacio "$HOME"
comprobar "no deja carpetas temporales" test -z "$(find "$P" -name '.instalando-*')"
comprobar "informa de lo instalado" salida_dice "instalada   $P/.claude/skills/adr"
rm "$P/.claude/skills/adr/.pack-oshytech"
comprobar "la copia es idéntica al original" diff -r "$PACK/skills/adr" "$P/.claude/skills/adr"

P="$(proyecto igual)"
ejecutar "$P" --skills=adr --herramienta=codex
comprobar "admite la forma --opcion=valor" test -f "$P/.agents/skills/adr/SKILL.md"

P="$(proyecto "con espacios")"
ejecutar "$P" --skills adr
comprobar "funciona en una ruta con espacios" test -f "$P/.claude/skills/adr/SKILL.md"

# --- --todas ---------------------------------------------------------------------
P="$(proyecto todas)"
ejecutar "$P" --todas
comprobar "--todas termina con 0" codigo_es 0
comprobar "--todas instala todas las skills del pack" test "$(cuenta_dirs "$P/.claude/skills")" -eq "$TOTAL_PACK"
comprobar "--todas resume cuántas ha instalado" salida_dice "Instaladas: $TOTAL_PACK."

# --- --destino y --herramienta ---------------------------------------------------
P="$(proyecto usuario)"
ejecutar "$P" --skills adr --destino usuario
comprobar "--destino usuario instala en ~/.claude/skills" test -f "$HOME/.claude/skills/adr/SKILL.md"
comprobar "--destino usuario no toca el proyecto" esta_vacio "$P"

ejecutar "$P" --skills tdd --destino usuario --herramienta codex
comprobar "usuario y codex instala en ~/.agents/skills" test -f "$HOME/.agents/skills/tdd/SKILL.md"

P="$(proyecto codex)"
ejecutar "$P" --skills adr --herramienta codex
comprobar "--herramienta codex instala en .agents/skills" test -f "$P/.agents/skills/adr/SKILL.md"
comprobar "--herramienta codex no crea .claude" no_existe "$P/.claude"

P="$(proyecto ambas)"
ejecutar "$P" --skills adr --herramienta ambas
comprobar "--herramienta ambas instala en .claude/skills" test -f "$P/.claude/skills/adr/SKILL.md"
comprobar "--herramienta ambas instala en .agents/skills" test -f "$P/.agents/skills/adr/SKILL.md"

# --- --sin-evals -----------------------------------------------------------------
P="$(proyecto sin-evals)"
ejecutar "$P" --skills adr --sin-evals
comprobar "--sin-evals no copia la carpeta evals" no_existe "$P/.claude/skills/adr/evals"
comprobar "--sin-evals copia el resto" test -f "$P/.claude/skills/adr/scripts/nuevo-adr.sh"

# --- --dry-run -------------------------------------------------------------------
P="$(proyecto simulacion)"
ejecutar "$P" --todas --herramienta ambas --dry-run
comprobar "--dry-run termina con 0" codigo_es 0
comprobar "--dry-run no crea nada" esta_vacio "$P"
comprobar "--dry-run dice lo que haría" salida_dice "instalaría  $P/.claude/skills/adr"
comprobar "--dry-run avisa de que es una simulación" salida_dice "Simulación"

# --- No sobrescribe sin --forzar -------------------------------------------------
P="$(proyecto forzar)"
ejecutar "$P" --skills adr
printf 'Regla de nuestro equipo.\n' >> "$P/.claude/skills/adr/SKILL.md"
ejecutar "$P" --skills adr,tdd
comprobar "reinstalar sin --forzar termina con 0" codigo_es 0
comprobar "sin --forzar conserva los cambios locales" grep -q 'Regla de nuestro equipo' "$P/.claude/skills/adr/SKILL.md"
comprobar "sin --forzar avisa de la skill omitida" salida_dice "omitida     $P/.claude/skills/adr"
comprobar "sin --forzar instala las que faltaban" test -f "$P/.claude/skills/tdd/SKILL.md"
ejecutar "$P" --skills adr --forzar --dry-run
comprobar "--forzar con --dry-run conserva los cambios" grep -q 'Regla de nuestro equipo' "$P/.claude/skills/adr/SKILL.md"
comprobar "--forzar con --dry-run dice que sustituiría" salida_dice "sustituiría $P/.claude/skills/adr"
ejecutar "$P" --skills adr --forzar
comprobar "--forzar sustituye la skill" diff -q "$PACK/skills/adr/SKILL.md" "$P/.claude/skills/adr/SKILL.md"
comprobar "--forzar informa de la sustitución" salida_dice "sustituida  $P/.claude/skills/adr"

# --- --desinstalar ---------------------------------------------------------------
P="$(proyecto desinstalar)"
ejecutar "$P" --skills adr,tdd,pull-request --herramienta ambas
mkdir -p "$P/.claude/skills/mia"
printf 'Skill propia.\n' > "$P/.claude/skills/mia/SKILL.md"

ejecutar "$P" --desinstalar --skills adr --dry-run
comprobar "--desinstalar con --dry-run no borra nada" test -f "$P/.claude/skills/adr/SKILL.md"
comprobar "--desinstalar con --dry-run dice lo que borraría" salida_dice "borraría    $P/.claude/skills/adr"

ejecutar "$P" --desinstalar --skills adr
comprobar "--desinstalar termina con 0" codigo_es 0
comprobar "--desinstalar borra la skill pedida" no_existe "$P/.claude/skills/adr"
comprobar "--desinstalar conserva las demás skills del pack" test -f "$P/.claude/skills/tdd/SKILL.md"
comprobar "--desinstalar conserva las skills propias" test -f "$P/.claude/skills/mia/SKILL.md"
comprobar "--desinstalar solo actúa en la herramienta indicada" test -f "$P/.agents/skills/adr/SKILL.md"

ejecutar "$P" --desinstalar --skills adr
comprobar "desinstalar una skill que no está termina con 0" codigo_es 0
comprobar "y lo dice" salida_dice "no está     $P/.claude/skills/adr"

ejecutar "$P" --desinstalar --skills tdd --herramienta ambas
comprobar "--desinstalar con ambas borra de .claude/skills" no_existe "$P/.claude/skills/tdd"
comprobar "--desinstalar con ambas borra de .agents/skills" no_existe "$P/.agents/skills/tdd"

# Una skill con nombre del pack que no instaló el script: no se borra sin --forzar.
mkdir -p "$P/.claude/skills/revision-codigo"
printf 'Skill del equipo con el mismo nombre.\n' > "$P/.claude/skills/revision-codigo/SKILL.md"
ejecutar "$P" --desinstalar --todas
comprobar "--desinstalar --todas termina con 0" codigo_es 0
comprobar "conserva una carpeta que no instaló el script" test -f "$P/.claude/skills/revision-codigo/SKILL.md"
comprobar "y avisa de que la conserva" salida_dice "conservada  $P/.claude/skills/revision-codigo"
comprobar "borra las que sí instaló" no_existe "$P/.claude/skills/pull-request"
comprobar "sigue sin tocar las skills propias" test -f "$P/.claude/skills/mia/SKILL.md"
ejecutar "$P" --desinstalar --skills revision-codigo --forzar
comprobar "--desinstalar --forzar borra también esa carpeta" no_existe "$P/.claude/skills/revision-codigo"

# --- Ejecutado desde la carpeta del pack -----------------------------------------
# Se usa una copia del pack para no escribir nunca en la carpeta real.
COPIA="$TMP/copia-del-pack"
mkdir -p "$COPIA/skills"
cp "$INSTALAR" "$COPIA/instalar.sh"
cp -R "$PACK/skills/adr" "$COPIA/skills/adr"
INSTALAR_REAL="$INSTALAR"
INSTALAR="$COPIA/instalar.sh"

ejecutar "$COPIA" --todas
comprobar "dentro de la carpeta del pack se niega a instalar en «proyecto»" codigo_es 2
comprobar "y no crea .claude dentro del pack" no_existe "$COPIA/.claude"
ejecutar "$COPIA" --todas --dry-run
comprobar "dentro del pack, --dry-run funciona y avisa" salida_dice "Aviso: estás dentro de la carpeta del pack"
comprobar "dentro del pack, --dry-run termina con 0" codigo_es 0
ejecutar "$COPIA" --todas --destino usuario --herramienta codex
comprobar "dentro del pack, --destino usuario sí instala" test -f "$HOME/.agents/skills/adr/SKILL.md"
P="$(proyecto desde-copia)"
ejecutar "$P" --todas
comprobar "descubre las skills que hay junto al script" test "$(cuenta_dirs "$P/.claude/skills")" -eq 1
INSTALAR="$INSTALAR_REAL"

comprobar "la carpeta real del pack sigue sin .claude" no_existe "$PACK/.claude"
comprobar "la carpeta real del pack sigue sin .agents" no_existe "$PACK/.agents"

printf '\nPruebas de instalar.sh: %d correctas, %d fallidas.\n' "$PASAN" "$FALLAN"
[ "$FALLAN" -eq 0 ]
