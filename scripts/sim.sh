#!/usr/bin/env bash
# Atajo: simula el testbench de una carpeta del curso con los mismos comandos ghdl de las páginas.
#   scripts/sim.sh ejercicios/M01-01-simular-sin-placa              (el primer *_tb.vhd de la carpeta)
#   scripts/sim.sh ejercicios/M02-01-entity-y-architecture semisumador_tb
#   sim.sh  |  sim.sh semisumador_tb                                (dentro de la carpeta: scripts/ está en el PATH)
# Deja las ondas en <carpeta>/build/wave.ghw (ábrelas con Surfer). Sale con 1 si un assert falla.
set -euo pipefail
# Sin argumentos, la carpeta actual; si el primero no es una carpeta, es el testbench
if [[ $# -ge 1 && -d $1 ]]; then dir=$1; shift; else dir=.; fi
cd "$dir"
tb=${1:-$(basename "$(ls *_tb.vhd | head -1)" .vhd)}
mkdir -p build                                  # GHDL no crea la carpeta de trabajo
opts=(--std=08 --workdir=build)
ghdl -i "${opts[@]}" *.vhd                      # importa las fuentes a la librería work (no analiza)
ghdl -m "${opts[@]}" "$tb"                      # analiza lo necesario, en orden, y elabora
ghdl -r "${opts[@]}" "$tb" --assert-level=error --wave=build/wave.ghw
