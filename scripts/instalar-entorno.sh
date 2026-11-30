#!/usr/bin/env bash
# Instala las herramientas del curso en el Codespace (lo lanza postCreateCommand una sola vez).
#   GHDL (simulador VHDL), Yosys + Graphviz (esquema del circuito), make,
#   y un entorno de Python en /opt/venv con cocotb y pyyaml (solo para la placa virtual).
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt_opts=(-o Acquire::Retries=5 -o Acquire::http::Timeout=30)   # la red del Codespace a veces falla al arrancar
sudo apt-get "${apt_opts[@]}" update
sudo apt-get "${apt_opts[@]}" install -y --no-install-recommends \
  ghdl yosys graphviz make python3-venv python3-dev openssh-server
sudo python3 -m venv /opt/venv
sudo /opt/venv/bin/pip install --no-cache-dir cocotb pyyaml
# scripts/ en el PATH también por SSH (en VS Code lo pone remoteEnv): placa.sh y sim.sh desde cualquier carpeta
scripts_dir=$(cd "$(dirname "$0")" && pwd)
grep -qs "$scripts_dir" ~/.bashrc || echo "export PATH=\"$scripts_dir:/opt/venv/bin:\$PATH\"" >> ~/.bashrc
bash "$(dirname "$0")/arrancar-ssh.sh" || true   # terminal remota (gh codespace ssh); no la necesitas en el navegador
bash "$(dirname "$0")/comprobar-entorno.sh"
