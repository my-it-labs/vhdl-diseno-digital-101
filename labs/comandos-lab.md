# Comandos del laboratorio

Fichas de los comandos que usas en el curso. Primero los de **GHDL**, que son los que de verdad
hacen el trabajo; después los **atajos** del curso (`scripts/`, `make`), que solo los encadenan.
En las páginas siempre se ven los comandos `ghdl` completos; los atajos se usan cuando ya sabes qué hacen.

Todos se ejecutan desde la terminal del Codespace. Los de GHDL, **dentro de la carpeta del ejercicio**
(`cd ejercicios/Mxx-NN-…` o `cd construye/Mxx-NN-…`). Las opciones que se repiten:

| Opción | Qué hace |
|--------|----------|
| `--std=08` | Usa VHDL-2008 (el estándar del curso). Hay que ponerla en **todos** los comandos: si una fase usa otro estándar, no encuentra lo que analizó la anterior |
| `--workdir=build` | Guarda la librería `work` en la carpeta `build/`. GHDL **no la crea**: antes, `mkdir -p build` |
| `--assert-level=error` | Para la simulación con error (código de salida 1) en cuanto un `assert … severity error` falla. Sin ella, GHDL avisa, sigue y termina con 0 |
| `--wave=build/wave.ghw` | Graba las ondas de todas las señales en un fichero GHW, que abres con [Surfer](surfer.md) |

---

<a id="ghdl-a"></a>
## `ghdl -a` — analizar

**Qué hace:** lee cada fichero `.vhd`, comprueba la sintaxis y los tipos, y guarda sus unidades
(entidades y arquitecturas) en la librería `work`, en `build/work-obj08.cf`. Es la fase de «compilar».

```bash
# Crea la carpeta de trabajo (GHDL no la crea)
mkdir -p build
# Analiza los ficheros DE ABAJO ARRIBA: primero lo que otros usan, al final el testbench
ghdl -a --std=08 --workdir=build puerta_and.vhd puerta_and_tb.vhd
```

- **Necesita:** la carpeta `build/`.
- **Lee:** los `.vhd` que le pases, en ese orden.
- **Escribe:** `build/work-obj08.cf`, un catálogo **de texto** con lo analizado (con el backend mcode del curso no hay ficheros objeto).
- **Bien:** no dice nada y sale con 0.
- **Mal:** `fichero.vhd:línea:columna: mensaje` y sale con 1. Si un fichero usa una entidad que aún no está analizada: `unit "x" not found in library "work"`.

Lo que hay en el catálogo tras analizar la puerta AND:

```text
v 4
file "/workspaces/vhdl-diseno-digital-101/ejercicios/M01-01-simular-sin-placa/" "puerta_and.vhd" "5f46eb431752c42e68dcb80c5d01f241cfb8e3dc" "20261129063629.595":
  entity puerta_and at 4( 101) + 0 on 11;
  architecture rtl of puerta_and at 15( 402) + 0 on 12;
file "/workspaces/vhdl-diseno-digital-101/ejercicios/M01-01-simular-sin-placa/" "puerta_and_tb.vhd" "a95bbf349d3ea480a4c0876bfc7b595629d5f5e9" "20261129063629.595":
  entity puerta_and_tb at 3( 159) + 0 on 13;
  architecture sim of puerta_and_tb at 9( 312) + 0 on 14;
```

Por eso `entity work.puerta_and` funciona dentro del testbench: la entidad está en `work` porque se
**analizó antes**, no porque se «importe».

<a id="ghdl-e"></a>
## `ghdl -e` — elaborar

**Qué hace:** parte de la entidad de más arriba (el testbench), busca en `work` todo lo que instancia,
conecta las patillas y deja el circuito completo listo para simular.

```bash
# Elabora el testbench (se le pasa la ENTIDAD, no el fichero)
ghdl -e --std=08 --workdir=build puerta_and_tb
```

- **Necesita:** que todo esté analizado.
- **Bien:** no dice nada y sale con 0.
- **Mal:** `architecture "sim" of "x_tb" is obsoleted by entity "x"`: has vuelto a analizar un diseño y no lo que depende de él. Reanaliza también el testbench (o usa [`ghdl -m`](#ghdl-i-m)).

<a id="ghdl-r"></a>
## `ghdl -r` — ejecutar la simulación

**Qué hace:** ejecuta el circuito elaborado. El testbench mueve las entradas, el tiempo simulado avanza
con cada `wait` y los `assert` comparan las salidas con lo esperado.

```bash
# Simula: para con error si un assert falla y graba las ondas para Surfer
ghdl -r --std=08 --workdir=build puerta_and_tb --assert-level=error --wave=build/wave.ghw
# Código de salida: 0 = todo bien, 1 = algún assert ha fallado
echo $?
```

- **Escribe:** `build/wave.ghw` (si pasas `--wave`).
- **Bien:** los `report` del testbench, `simulation finished @…ns` y código 0.
- **Mal:** `(assertion error): …` con el mensaje del testbench, `ghdl:error: assertion failed` y código 1.

```text
puerta_and_tb.vhd:38:5:@50ns:(report note): puerta_and: 4 casos OK
simulation finished @50ns
0
```

Cada mensaje dice el **fichero**, la **línea y columna** del `report`, el **instante simulado** (`@50ns`)
y el texto.

<a id="ghdl-i-m"></a>
## `ghdl -i` + `ghdl -m` — importar y construir (con dependencias)

**Qué hace:** `-i` solo **registra** los ficheros en `work` sin analizarlos; `-m` mira qué necesita la
entidad que le pidas, analiza lo que falte **en el orden correcto** y la elabora. Así no te preocupas del
orden de los ficheros ni de las unidades obsoletas.

```bash
# Registra todos los .vhd de la carpeta (no analiza)
ghdl -i --std=08 --workdir=build *.vhd
# Analiza lo necesario, en orden, y elabora el testbench
ghdl -m --std=08 --workdir=build puerta_and_tb
```

Después se simula igual, con [`ghdl -r`](#ghdl-r).

<a id="ghdl-synth"></a>
## `ghdl --synth` + Yosys — ver el circuito

**Qué hace:** `ghdl --synth` convierte tu VHDL en el **circuito** que describe (una netlist en Verilog);
Yosys lo dibuja como un esquema SVG. Sirve para ver qué hardware sale de tu código: puertas, multiplexores,
flip-flops… o un latch que no querías. Un testbench **no** se sintetiza: se sintetiza el diseño.

```bash
# El diseño tiene que estar ANALIZADO (ghdl -a; con ghdl -i solo queda registrado y --synth falla)
ghdl -a --std=08 --workdir=build puerta_and.vhd
# Sintetiza la entidad a Verilog
ghdl --synth --std=08 --workdir=build --out=verilog puerta_and > build/puerta_and.v
# Dibuja el circuito: deja build/puerta_and.svg
yosys -q -p "read_verilog build/puerta_and.v; proc; opt; clean -purge; show -format svg -prefix build/puerta_and puerta_and"
```

Lo que escribe `ghdl --synth` para la puerta AND (cada `assign` es una puerta, con la línea del VHDL de la que sale):

```text
module puerta_and
  (input  a,
   input  b,
   output y,
   output z);
  wire n2_o;
  wire n3_o;
  assign y = n2_o;
  assign z = n3_o;
  /* puerta_and.vhd:17:10  */
  assign n2_o = a & b;
  /* puerta_and.vhd:18:10  */
  assign n3_o = a ^ b;
endmodule
```

Abre `build/puerta_and.svg` en el editor para ver el dibujo. Cómo se lee:

- `show` dibuja **celdas** (rectángulos con su operación: `$and`, `$xor`, `$mux`, `$dff`…), no los símbolos clásicos de puertas.
- Los cables intermedios se llaman como en el Verilog (`n2_o`), no como tus señales.
- `ghdl --synth` **conserva la jerarquía** (un `module` por entidad) y `show` dibuja un solo nivel: si tu diseño instancia otros, verás sus cajas. Para ver las puertas de todo el circuito, añade `flatten;` después de `proc;` (M07-01).
- Un **latch** no se ve en este dibujo: lo delata `ghdl --synth` con `latch infered for net …` (M03-03).

<a id="sim-sh"></a>
## `scripts/sim.sh` — atajo para simular

**Qué hace:** los mismos pasos que harías a mano en la carpeta: `mkdir -p build`, `ghdl -i *.vhd`,
`ghdl -m <tb>` y `ghdl -r <tb> --assert-level=error --wave=build/wave.ghw`. Si no le dices qué testbench,
usa el primer `*_tb.vhd` de la carpeta.

Desde la raíz del repositorio, con la carpeta:

```bash
scripts/sim.sh ejercicios/M01-01-simular-sin-placa
```

Dentro de la carpeta del ejercicio, sin ruta (`scripts/` está en el `PATH` del Codespace); con un
testbench concreto si la carpeta tiene varios:

```bash
sim.sh
sim.sh semisumador_tb
```

- **Bien / mal:** lo mismo que [`ghdl -r`](#ghdl-r); sale con 1 si un `assert` falla.

<details>
<summary>Qué hace por dentro (<code>scripts/sim.sh</code>)</summary>

```bash
cd "$dir"
tb=${2:-$(basename "$(ls *_tb.vhd | head -1)" .vhd)}
mkdir -p build                                  # GHDL no crea la carpeta de trabajo
opts=(--std=08 --workdir=build)
ghdl -i "${opts[@]}" *.vhd                      # importa las fuentes a la librería work (no analiza)
ghdl -m "${opts[@]}" "$tb"                      # analiza lo necesario, en orden, y elabora
ghdl -r "${opts[@]}" "$tb" --assert-level=error --wave=build/wave.ghw
```

</details>

<a id="esquema-sh"></a>
## `scripts/esquema.sh` — atajo para el esquema

**Qué hace:** `ghdl -i` y `ghdl -m <entidad>` (que analiza lo necesario), `ghdl --synth` y Yosys, como en [la ficha del esquema](#ghdl-synth). Deja
`build/<entidad>.svg` en la carpeta.

Desde la raíz, carpeta y entidad; dentro de la carpeta, solo la entidad:

```bash
scripts/esquema.sh ejercicios/M01-01-simular-sin-placa puerta_and
```

```bash
esquema.sh puerta_and
```

<a id="placa-sh"></a>
## `scripts/placa.sh` — placa virtual

**Qué hace:** monta el **diseño** de una carpeta (no el testbench) en la [placa virtual](placa-virtual.md):
lo analiza y elabora con `ghdl -i` y `ghdl -m`, genera su esquema con Yosys y lo simula «en vivo» conectado
por VPI a un programa del curso (`tools/placa/placa.py`, con cocotb) que sirve una página en el puerto **8080**.

Desde la raíz del repositorio, con la carpeta (debe tener `placa.yaml`):

```bash
scripts/placa.sh ejercicios/M01-01-simular-sin-placa
```

Dentro de la carpeta, sin ruta:

```bash
placa.sh
```

- **Necesita:** `placa.yaml` en la carpeta y el puerto 8080 libre.
- **Bien:** termina con `Placa virtual de 'puerta_and' en http://localhost:8080  (Ctrl+C para parar)` y Codespaces abre la página (o la ves en la pestaña **PUERTOS** (PORTS), puerto 8080, «Placa virtual»).
- **Mal:** `port is already allocated` o `Address already in use`: ya hay otra placa abierta; párala con `Ctrl+C` en su terminal.
- **Para terminar:** `Ctrl+C`.

<a id="probar-curso-sh"></a>
## `scripts/probar-curso.sh` y `make test` — probar todo

**Qué hace:** prueba todos los ejercicios del repositorio: cada testbench de `ejercicios/` tiene que pasar,
y cada pieza de `construye/` tiene que **fallar** con el esqueleto sin rellenar y **pasar** con su solución.
Es una batería de **regresión**: si cambias algo y rompes otra cosa, lo ves.

```bash
# Todo el curso
scripts/probar-curso.sh
# Solo un módulo (filtra por nombre de carpeta)
scripts/probar-curso.sh M01
```

```text
OK     dado         ejercicios/M01-01-simular-sin-placa
```

<a id="make"></a>
## `make` — atajos

```bash
# Simula una carpeta (scripts/sim.sh)
make sim D=ejercicios/M01-01-simular-sin-placa
# Placa virtual de una carpeta (scripts/placa.sh)
make placa D=ejercicios/M01-01-simular-sin-placa
# Prueba todo el curso (scripts/probar-curso.sh)
make test
# Borra todas las carpetas build/
make clean
```

<a id="comprobar-entorno-sh"></a>
## `scripts/comprobar-entorno.sh` — ¿está todo instalado?

**Qué hace:** pregunta su versión a cada herramienta del curso y busca la librería VPI de GHDL
(`libghdlvpi.so`), que necesita la placa virtual.

```bash
# Comprueba las herramientas del curso
scripts/comprobar-entorno.sh
```

```text
Herramientas del curso:
  ghdl       GHDL 4.1.0 (Ubuntu 4.1.0+dfsg-0ubuntu2.1) [Dunoon edition]
  vpi        /usr/lib/ghdl/mcode/libghdlvpi.so
  yosys      Yosys 0.33 (git sha1 2584903a060)
  dot        dot - graphviz version 2.43.0 (0)
  cocotb     2.1.0
  make       GNU Make 4.3
Entorno listo
```

Si una línea dice `FALTA`, la instalación del Codespace no terminó: vuelve a lanzarla.

```bash
# Reinstala las herramientas del curso
bash scripts/instalar-entorno.sh
```
