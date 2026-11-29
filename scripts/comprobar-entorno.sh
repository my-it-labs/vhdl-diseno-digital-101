#!/usr/bin/env bash
# Comprueba que están las herramientas del curso y dice qué versión hay de cada una.
export PATH=/opt/venv/bin:$PATH
ok=0
comprobar() {   # comprobar "nombre" comando...
  local nombre=$1; shift
  if salida=$("$@" 2>/dev/null | head -1) && [ -n "$salida" ]; then
    printf '  %-10s %s\n' "$nombre" "$salida"
  else
    printf '  %-10s FALTA\n' "$nombre"; ok=1
  fi
}
echo "Herramientas del curso:"
comprobar ghdl     ghdl --version
comprobar vpi      bash -c 'find /usr/lib -name libghdlvpi.so 2>/dev/null | head -1'
comprobar yosys    yosys -V
comprobar dot      bash -c 'dot -V 2>&1'
comprobar cocotb   cocotb-config --version
comprobar make     make --version
[ $ok = 0 ] && echo "Entorno listo" || { echo "Falta alguna herramienta"; exit 1; }
