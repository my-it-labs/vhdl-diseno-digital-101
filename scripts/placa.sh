#!/usr/bin/env bash
# Placa virtual: simula el diseño de una carpeta "en vivo" y lo muestra en el navegador (puerto 8080).
#   scripts/placa.sh ejercicios/M03-02-decodificador-7-segmentos     (la carpeta debe tener placa.yaml)
#   placa.sh                                                          (dentro de la carpeta: scripts/ está en el PATH)
# Ctrl+C para parar.
set -euo pipefail
dir=${1:-.}                                     # sin argumento, la carpeta actual
[[ -f $dir/placa.yaml ]] || { echo "uso: placa.sh [carpeta con placa.yaml]  (no hay placa.yaml en $dir)" >&2; exit 2; }
herramienta=$(cd "$(dirname "$0")/../tools/placa" && pwd)
export PATH=/opt/venv/bin:$PATH                 # cocotb vive en el entorno de Python del curso
cd "$dir"
export PLACA_CONFIG=$PWD/placa.yaml
top=$(python3 -c 'import yaml,os; print(yaml.safe_load(open(os.environ["PLACA_CONFIG"]))["top"])')
mkdir -p build
opts=(--std=08 --workdir=build)
ghdl -i "${opts[@]}" *.vhd                      # importar fuentes a la librería work
ghdl -m "${opts[@]}" "$top"                     # analizar + elaborar el DISEÑO (no el testbench)

# Esquema: sintetiza a Verilog y lo dibuja con Yosys (si falla, la placa funciona igual)
ghdl --synth "${opts[@]}" --out=verilog "$top" > build/esquema.v 2>/dev/null \
  && yosys -q -p "read_verilog build/esquema.v; proc; opt; clean -purge; show -format svg -prefix build/esquema $top" \
  || echo ">> (no se pudo generar el esquema)"

# cocotb: el "testbench" es tools/placa/placa.py, cargado dentro de GHDL por VPI
export PYTHONPATH=$herramienta
export COCOTB_RESULTS_FILE=build/results.xml    # informe JUnit de cocotb (aquí no sirve, pero lo escribe)
export COCOTB_TEST_MODULES=placa COCOTB_TOPLEVEL=$top TOPLEVEL_LANG=vhdl
export PYGPI_PYTHON_BIN=$(command -v python3)
export GPI_USERS="$(cocotb-config --libpython);$(cocotb-config --pygpi-entry-point)"
# generics del placa.yaml -> opciones -gNOMBRE=valor (p. ej. para escalar el reloj)
genericos=$(python3 -c 'import yaml,os; c=yaml.safe_load(open(os.environ["PLACA_CONFIG"]))
print(" ".join(f"-g{k}={v}" for k, v in (c.get("genericos") or {}).items()))')
ghdl -r "${opts[@]}" "$top" $genericos --vpi="$(cocotb-config --lib-name-path vpi ghdl)"
