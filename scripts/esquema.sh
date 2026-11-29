#!/usr/bin/env bash
# Atajo: dibuja el circuito que GHDL sintetiza a partir de tu VHDL (SVG con Yosys).
#   scripts/esquema.sh ejercicios/M01-02-puertas-y-tablas-de-verdad puertas
# Deja <carpeta>/build/<entidad>.svg (ábrelo en el editor).
set -euo pipefail
dir=${1:?uso: scripts/esquema.sh <carpeta> <entidad>}
top=${2:?falta la entidad}
cd "$dir"
mkdir -p build
opts=(--std=08 --workdir=build)
ghdl -i "${opts[@]}" *.vhd                      # registra las fuentes
ghdl -m "${opts[@]}" "$top"                     # analiza lo necesario (--synth necesita unidades analizadas)
ghdl --synth "${opts[@]}" --out=verilog "$top" > "build/$top.v"
yosys -q -p "read_verilog build/$top.v; proc; opt; clean -purge; show -format svg -prefix build/$top $top"
echo "esquema: $dir/build/$top.svg"
