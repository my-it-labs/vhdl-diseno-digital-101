#!/usr/bin/env bash
# Instala las herramientas del curso en el Codespace (lo lanza postCreateCommand una sola vez).
#   GHDL (simulador VHDL), Yosys + Graphviz (esquema del circuito), make,
#   y un entorno de Python en /opt/venv con cocotb y pyyaml (solo para la placa virtual).
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  ghdl yosys graphviz make python3-venv python3-dev
sudo python3 -m venv /opt/venv
sudo /opt/venv/bin/pip install --no-cache-dir cocotb pyyaml
bash "$(dirname "$0")/comprobar-entorno.sh"
