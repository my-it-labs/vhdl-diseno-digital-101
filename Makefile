# Atajos del curso (los comandos ghdl completos están en cada página y en labs/comandos-lab.md).
#   make sim   D=ejercicios/M01-01-simular-sin-placa      simula el testbench de esa carpeta
#   make placa D=ejercicios/M03-02-decodificador-7-segmentos   placa virtual en el puerto 8080
#   make test                                             prueba todos los ejercicios del curso
#   make clean                                            borra todas las carpetas build/
D ?= ejercicios/M01-01-simular-sin-placa
.PHONY: sim placa test clean
sim:
	@scripts/sim.sh $(D)
placa:
	@scripts/placa.sh $(D)
test:
	@scripts/probar-curso.sh
clean:
	rm -rf ejercicios/*/build construye/*/build
