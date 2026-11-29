#!/usr/bin/env bash
# Prueba todos los ejercicios del curso (para el formador o para comprobar tu fork):
#   ejercicios/*  -> cada testbench pasa con el diseño dado (y con solucion/ si la hay)
#   construye/*   -> cada testbench FALLA con el esqueleto y PASA con solucion/
# Uso: scripts/probar-curso.sh [filtro]      p. ej. scripts/probar-curso.sh M03
set -uo pipefail
shopt -s nullglob
raiz=$(cd "$(dirname "$0")/.." && pwd)
filtro=${1:-}
fallos=0
correr() {   # correr <carpeta-copia> -> 0 si todos sus tb pasan
  local d=$1 tb r=0
  for tb in "$d"/*_tb.vhd; do
    bash "$raiz/scripts/sim.sh" "$d" "$(basename "$tb" .vhd)" >/dev/null 2>&1 || r=1
  done
  return $r
}
copia() {    # copia <carpeta> [con-solucion] -> ruta de una copia temporal
  local t; t=$(mktemp -d)
  cp "$1"/*.vhd "$t"/ 2>/dev/null; [ -f "$1/placa.yaml" ] && cp "$1/placa.yaml" "$t"/
  [ "${2:-}" = sol ] && cp "$1"/solucion/*.vhd "$t"/
  echo "$t"
}
informe() { printf '%-6s %-12s %s\n' "$1" "$2" "$3"; [ "$1" = OK ] || fallos=1; }

for d in "$raiz"/ejercicios/*/; do
  n=$(basename "$d"); [[ $n == *"$filtro"* ]] || continue
  t=$(copia "$d"); correr "$t" && informe OK dado "ejercicios/$n" || informe FALLO dado "ejercicios/$n"; rm -rf "$t"
  if [ -d "$d/solucion" ]; then
    t=$(copia "$d" sol); correr "$t" && informe OK solucion "ejercicios/$n" || informe FALLO solucion "ejercicios/$n"; rm -rf "$t"
  fi
done
for d in "$raiz"/construye/*/; do
  n=$(basename "$d"); [[ $n == *"$filtro"* ]] || continue
  t=$(copia "$d"); correr "$t" && informe FALLO "esqueleto" "construye/$n (debería fallar)" || informe OK esqueleto "construye/$n (falla, como debe)"; rm -rf "$t"
  t=$(copia "$d" sol); correr "$t" && informe OK solucion "construye/$n" || informe FALLO solucion "construye/$n"; rm -rf "$t"
done
exit $fallos
