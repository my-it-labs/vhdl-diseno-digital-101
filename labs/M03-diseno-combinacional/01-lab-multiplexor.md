# Lab — Multiplexor

[← Página anterior](00-describir-combinacional.md) · [Siguiente página →](02-lab-decodificador-7-segmentos.md)

En este lab practicas las **[asignaciones concurrentes](../glosario/02-lenguaje-vhdl.md#asignacion-concurrente)** con el bloque combinacional más usado: el
**[multiplexor](../glosario/03-combinacional.md#multiplexor)**. El ejercicio es un multiplexor 4 a 1 de 4 bits escrito de dos maneras, con
`when … else` (`mux4.vhd`) y con `with … select` (`mux4_sel.vhd`), y un [testbench](../glosario/01-diseno-digital.md#testbench) que prueba las dos
con los mismos casos. Lo verás en el esquema de [Yosys](../glosario/01-diseno-digital.md#yosys), lo romperás y lo moverás en la [placa virtual](../glosario/01-diseno-digital.md#placa-virtual).
Carpeta: `ejercicios/M03-01-multiplexor/`. Al final construyes tú una [ALU](../glosario/03-combinacional.md#alu) de 4 bits, que es un
multiplexor de operaciones.

### Objetivo

Comprender qué es un multiplexor descrito con asignaciones concurrentes: cómo funciona, cómo debe ser,
cómo se detectan sus debilidades y cómo se mejora.

### Punto de partida

- Codespace del curso abierto (o el contenedor local del curso), con la terminal en la raíz del repositorio.
- Ejercicio: `ejercicios/M03-01-multiplexor/`, con `mux4.vhd`, `mux4_sel.vhd`, `mux4_tb.vhd` y `placa.yaml`.
- Si has tocado los ficheros en otro intento, vuelve al estado de partida:

Deshace tus cambios en la carpeta del ejercicio:

```bash
git checkout -- ejercicios/M03-01-multiplexor
```

Entra en la carpeta:

```bash
cd ejercicios/M03-01-multiplexor
```

### Qué está pasando

Un multiplexor es un **conmutador de cables**: tiene varias entradas de datos, una entrada de selección
y una salida, y deja pasar a la salida la entrada que indica el selector. En un circuito real está en
todas partes: elige qué registro va a la ALU, qué dato sale por un bus compartido, qué cifra se muestra
en cada momento en un [display](../glosario/03-combinacional.md#display-7-segmentos) multiplexado.

```text
          ┌────────┐
   a ─4─▶│ 00     │
   b ─4─▶│ 01     │
   c ─4─▶│ 10     ├─4─▶ y
   d ─4─▶│ 11     │
          └───▲────┘
              │2
             sel
```

| En un circuito real | En este lab |
|---------------------|-------------|
| Cuatro fuentes de datos de 4 bits | `a`, `b`, `c`, `d` |
| La señal de control que elige | `sel`, de 2 bits |
| El bus de salida | `y` |

En VHDL no hay una palabra `mux`: se **describe** con una asignación concurrente. Hay dos formas, y las
dos son una sola sentencia que está **siempre activa**: cuando cambia una entrada, la salida se recalcula.

| Forma | Cómo se lee | Qué describe |
|-------|-------------|--------------|
| `y <= a when sel = "00" else b when …` | «si…, si no si…»: las condiciones se miran **en orden** | Una cadena de multiplexores con prioridad |
| `with sel select y <= a when "00", …` | «según `sel`»: una fila por valor, todas al mismo nivel | Una tabla: un multiplexor de N entradas |

### 1 — Leer el testbench: la especificación

Antes de mirar el diseño, abre el testbench
[`mux4_tb.vhd`](../../ejercicios/M03-01-multiplexor/mux4_tb.vhd). [Instancia](../glosario/07-buenas-practicas.md#instancia) **los dos** multiplexores
(`dut_when` y `dut_sel`) conectados a las mismas entradas, y cada caso comprueba las dos salidas:

```vhdl
  dut_when: entity work.mux4
    port map (a => a, b => b, c => c, d => d, sel => sel, y => y_when);

  dut_sel: entity work.mux4_sel
    port map (a => a, b => b, c => c, d => d, sel => sel, y => y_sel);
```

Los casos están escritos como una tabla. Los cuatro primeros recorren `sel`; los siguientes dejan
`sel` fijo y cambian la entrada elegida (la salida la sigue) o las que no están elegidas (no influyen):

```vhdl
    --       a       b       c       d       sel   y esperado
    probar("0011", "0101", "1010", "1100", "00", "0011", "a");
    probar("0011", "0101", "1010", "1100", "01", "0101", "b");
    probar("0011", "0101", "1010", "1100", "10", "1010", "c");
    probar("0011", "0101", "1010", "1100", "11", "1100", "d");
```

Los valores de `a`, `b`, `c` y `d` son distintos entre sí (`3`, `5`, `A`, `C` en hexadecimal): si el
multiplexor deja pasar la entrada equivocada, el valor de `y` lo delata.

### 2 — Leer los dos diseños

Abre [`mux4.vhd`](../../ejercicios/M03-01-multiplexor/mux4.vhd) y
[`mux4_sel.vhd`](../../ejercicios/M03-01-multiplexor/mux4_sel.vhd). Las dos entidades tienen las mismas
patillas; cambia solo la arquitectura:

```vhdl
-- mux4.vhd: asignación condicional, el «ternario» de VHDL encadenado
  y <= a when sel = "00" else
       b when sel = "01" else
       c when sel = "10" else
       d;                       -- último else: para todo lo demás

-- mux4_sel.vhd: asignación selectiva, una tabla
  with sel select y <=
    a when "00",
    b when "01",
    c when "10",
    d when others;              -- others: "11" y el resto de combinaciones de std_logic
```

El último `else` y el `when others` no sobran: `sel` es `std_logic_vector` y cada bit puede valer
`'U'`, `'X'`, `'Z'`… además de `'0'` y `'1'`. Hay que decir qué sale **siempre**.

### 3 — Analizar, elaborar y simular

Compila los tres ficheros de abajo arriba (primero los diseños, al final el testbench), elabora el
testbench y simúlalo.

GHDL no crea la carpeta de trabajo:

```bash
mkdir -p build
```

Analiza: los dos diseños y después el testbench que los usa.

```bash
ghdl -a --std=08 --workdir=build mux4.vhd mux4_sel.vhd mux4_tb.vhd
```

Elabora el testbench (la entidad, no el fichero):

```bash
ghdl -e --std=08 --workdir=build mux4_tb
```

Simula, para con error si un assert falla y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build mux4_tb --assert-level=error --wave=build/wave.ghw
echo $?   # 0 = todo bien
```

Fichas: [`ghdl -a`](../comandos-lab.md#ghdl-a) · [`ghdl -e`](../comandos-lab.md#ghdl-e) · [`ghdl -r`](../comandos-lab.md#ghdl-r).

**Resultado esperado:**

```text
mux4_tb.vhd:55:5:@90ns:(report note): mux4 y mux4_sel: 8 casos OK
simulation finished @90ns
0
```

Ocho casos, cada uno de 10 ns, más el `wait for T` final: la simulación termina en 90 ns. Las dos
descripciones han dado lo mismo en los ocho casos.

### 4 — Ver las ondas en Surfer

Abre `build/wave.ghw` con [Surfer](../glosario/01-diseno-digital.md#surfer) ([cómo abrirlo](../surfer.md#abrir)). En **Scopes** haz clic en
`mux4_tb` y añade, desde **Variables**, **todas** las entradas y las dos salidas: `sel`, `a`, `b`, `c`,
`d`, `y_when` e `y_sel` ([añadir señales](../surfer.md#anadir-senales)).

- Pon `sel` en **Binary** y los buses de datos en **Unsigned** ([formato de bus](../surfer.md#formato-bus)).
- Entre 0 y 40 ns, `sel` vale `00`, `01`, `10`, `11` e `y_when` toma 3, 5, 10 y 12: la entrada elegida.
- Entre 40 y 70 ns, `sel` se queda en `10` y `c` pasa de 10 a 6: `y` lo sigue. En el caso de 60 ns
  cambian `a`, `b` y `d` a 15 y `y` no se mueve.
- `y_when` e `y_sel` son idénticas en toda la simulación.

```bash
# Abre las ondas desde la terminal (o haz clic en build/wave.ghw en el Explorador)
code build/wave.ghw
```

![Ondas de mux4_tb en decimal con el cursor en 35 ns: sel = 3 e y_when = y_sel = 12, el valor de d](../img/M03-01-surfer-cursor.png)

### 5 — Ver el esquema de cada versión con Yosys

El testbench dice que se comportan igual. ¿Son el mismo circuito? Sintetiza cada entidad a Verilog
con [GHDL](../glosario/01-diseno-digital.md#ghdl) y dibújala con Yosys ([ficha](../comandos-lab.md#ghdl-synth)).

Sintetiza las dos entidades a Verilog (el diseño ya está analizado en `build/`):

```bash
ghdl --synth --std=08 --workdir=build --out=verilog mux4 > build/mux4.v
ghdl --synth --std=08 --workdir=build --out=verilog mux4_sel > build/mux4_sel.v
```

Dibuja cada una: deja `build/mux4.svg` y `build/mux4_sel.svg`.

```bash
yosys -q -p "read_verilog build/mux4.v; proc; opt; clean -purge; show -format svg -prefix build/mux4 mux4"
yosys -q -p "read_verilog build/mux4_sel.v; proc; opt; clean -purge; show -format svg -prefix build/mux4_sel mux4_sel"
```

Mira el Verilog de la versión when ... else:

```bash
cat build/mux4.v
```

**Resultado esperado** (el Verilog de `mux4`):

```text
module mux4
  (input  [3:0] a,
   input  [3:0] b,
   input  [3:0] c,
   input  [3:0] d,
   input  [1:0] sel,
   output [3:0] y);
  wire n2_o;
  wire [3:0] n3_o;
  wire n5_o;
  wire [3:0] n6_o;
  wire n8_o;
  wire [3:0] n9_o;
  assign y = n3_o;
  /* mux4.vhd:18:19  */
  assign n2_o = sel == 2'b00;
  /* mux4.vhd:18:10  */
  assign n3_o = n2_o ? a : n6_o;
  /* mux4.vhd:19:19  */
  assign n5_o = sel == 2'b01;
  /* mux4.vhd:18:26  */
  assign n6_o = n5_o ? b : n9_o;
  /* mux4.vhd:20:19  */
  assign n8_o = sel == 2'b10;
  /* mux4.vhd:19:26  */
  assign n9_o = n8_o ? c : d;
endmodule
```

Cada `when` es un [comparador](../glosario/03-combinacional.md#comparador) (`sel == 2'b00`) y un multiplexor 2 a 1 (`? :`), y cada uno elige entre
su entrada y **lo que queda de la cadena**. Para contar las celdas de cada esquema sin abrir el dibujo,
Yosys tiene `stat`:

```bash
# Cuenta las celdas de cada circuito
yosys -p "read_verilog build/mux4.v; proc; opt; clean -purge; stat" | grep -A4 "Number of cells"
yosys -p "read_verilog build/mux4_sel.v; proc; opt; clean -purge; stat" | grep -A4 "Number of cells"
```

**Resultado esperado:**

```text
   Number of cells:                  6
     $eq                             2
     $logic_not                      1
     $mux                            3
--
   Number of cells:                  7
     $eq                             5
     $logic_not                      1
     $pmux                           1
```

Abre `build/mux4.svg` y `build/mux4_sel.svg` en el editor. Cómo se lee:

| | `mux4` (when … else) | `mux4_sel` (with … select) |
|--|----------------------|----------------------------|
| Celda de selección | Tres `$mux` (2 a 1) encadenados | Un único `$pmux` (multiplexor de N entradas) |
| Comparadores | `$eq` y un `$logic_not` (para `sel = "00"`, que es «`sel` es cero») | `$eq` por cada valor y un `$logic_not` |
| Prioridad | Sí: el primer `$mux` manda sobre los demás | No: las opciones son exclusivas |

**No salen iguales**, y no pasa nada: son dos circuitos distintos que dan la misma función, como lo
demuestra el testbench. Una herramienta de [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) para una FPGA los dejaría en lo mismo al optimizar.
Lo que cuenta es la lección: `when … else` describe prioridad; `with … select`, una tabla.

### 6 — Romper: quitar el `others`

En `mux4_sel.vhd`, cambia la última opción `d when others;` por `d when "11";`. Parece lo mismo: con dos
bits hay cuatro combinaciones y están las cuatro. Vuelve a analizar.

```bash
# Analiza solo el diseño cambiado
ghdl -a --std=08 --workdir=build mux4_sel.vhd
echo $?
```

**Resultado esperado:**

```text
mux4_sel.vhd:18:7:error: missing choice(s)
    a when "00",
      ^
1
```

GHDL no lo deja pasar: para un `std_logic_vector(1 downto 0)` no hay 4 combinaciones, sino 81
([9 valores](../glosario/02-lenguaje-vhdl.md#std-logic) por bit), y un `with … select` tiene que cubrirlas **todas**. `others` es la forma de decirlo.
Vuelve a poner `d when others;`.

### 7 — Romper: quitar el último `else`

Ahora en `mux4.vhd`. Borra el último `else` y la línea `d;`, de modo que la asignación termine en
`c when sel = "10";`:

```vhdl
  y <= a when sel = "00" else
       b when sel = "01" else
       c when sel = "10";
```

Analiza todo de nuevo y simula.

Reanaliza los tres ficheros (si analizas solo el diseño, el testbench queda obsoleto):

```bash
ghdl -a --std=08 --workdir=build mux4.vhd mux4_sel.vhd mux4_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build mux4_tb
```

```bash
ghdl -r --std=08 --workdir=build mux4_tb --assert-level=error
echo $?
```

**Resultado esperado:**

```text
mux4_tb.vhd:32:7:@40ns:(assertion error): sel=11: se esperaba y=1100 (d), pero mux4 da y=1010
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

Aquí **no hay error de compilación**: sin el último `else`, VHDL entiende «si ninguna condición se
cumple, `y` **no cambia**». Con `sel = "11"`, `y` se queda con lo que tenía, `1010` (la `c` del caso
anterior). Un circuito que recuerda su valor anterior no es combinacional: es un **[latch](../glosario/03-combinacional.md#latch)**. La síntesis
lo dice claro:

```bash
# Intenta sintetizar la versión sin último else
ghdl --synth --std=08 --workdir=build --out=verilog mux4 > build/mux4.v
```

**Resultado esperado:**

```text
mux4.vhd:18:3:error: latch infered for net "y" (use --latches)
  y <= a when sel = "00" else   -- el «ternario» de VHDL, encadenado
  ^
```

GHDL se niega a sintetizarlo salvo que le digas explícitamente que aceptas latches (`--latches`). El
latch involuntario se trabaja a fondo en el lab del comparador. Vuelve a dejar el `else` y la línea `d;`.

### 8 — Romper: una prioridad mal puesta

Con `when … else` el orden importa cuando las condiciones **se solapan**. Un compañero razona «si el
bit alto de `sel` es 1, es `c`» y escribe la primera condición así:

```vhdl
  y <= c when sel(1) = '1' else -- «si el bit alto es 1, es c»... ¿seguro?
       a when sel = "00" else
       b when sel = "01" else
       d;
```

Cámbialo en `mux4.vhd`, reanaliza y simula con los comandos del paso 7.

**Resultado esperado:**

```text
mux4_tb.vhd:32:7:@40ns:(assertion error): sel=11: se esperaba y=1100 (d), pero mux4 da y=1010
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

`sel(1) = '1'` es cierto con `10` y **también con `11`**. Como es la primera condición, gana, y `d` ya
no sale nunca. El compilador no puede saber que te has equivocado: el testbench sí. **El testbench es la
especificación**: se arregla el diseño, no el test. Deja `mux4.vhd` como estaba:

```bash
# Vuelve al diseño original
git checkout -- mux4.vhd mux4_sel.vhd
```

### 9 — Míralo en la placa virtual

Pasa el testbench → míralo en la placa. El `placa.yaml` de la carpeta monta `mux4` con las cuatro
entradas de datos y el selector en interruptores (18 en total) y la salida en LEDs.

```bash
# Desde la raíz del repositorio  (ficha: ../comandos-lab.md#placa-sh)
cd ../..
scripts/placa.sh ejercicios/M03-01-multiplexor
```

**Resultado esperado** (última línea):

```text
     0.00ns INFO     cocotb.mux4                        Placa virtual de 'mux4' en http://localhost:8080  (Ctrl+C para parar)
```

Abre la página ([cómo](../placa-virtual.md#arrancar)). En **ENTRADAS** pon `a = 3`, `b = 5`, `c = 10`,
`d = 12` y `sel = 10`: en **SALIDAS**, `y` vale **10** (`1010`). Cambia `sel` a `11`: `y` pasa a **12**.
Mueve los interruptores de `a`: con `sel = 11`, `y` no se inmuta. Abajo, en **Esquema sintetizado
(Yosys)**, está el mismo circuito del paso 5. Para con `Ctrl+C`.

La placa enseña; el testbench con `assert` garantiza.

## Comprueba tu entendimiento

**Las dos versiones, la misma especificación**
Simula con el atajo del curso ([ficha](../comandos-lab.md#sim-sh)), que hace los mismos pasos del paso 3:

```bash
# Desde la raíz del repositorio
scripts/sim.sh ejercicios/M03-01-multiplexor
```

→ `mux4 y mux4_sel: 8 casos OK` y `simulation finished @90ns`.

**El último else es obligatorio**
Quita el último `else` de `mux4.vhd` y simula.
→ Compila, pero el caso `sel=11` falla con `pero mux4 da y=1010`: la salida se ha quedado con el valor
anterior.

**El others es obligatorio**
Cambia `when others` por `when "11"` en `mux4_sel.vhd` y analiza.
→ `error: missing choice(s)`: no compila.

## Experimenta

**¿Importa el orden de los `when`?** Antes de cambiar nada, predice: si escribes las condiciones de
`mux4.vhd` al revés (`d when sel = "11" else c when sel = "10" else b when sel = "01" else a;`), ¿el
testbench sigue pasando? ¿Cambia el circuito?

En `ejercicios/M03-01-multiplexor`, con `mux4.vhd` en orden inverso:

```bash
ghdl -a --std=08 --workdir=build mux4.vhd mux4_sel.vhd mux4_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build mux4_tb
```

```bash
ghdl -r --std=08 --workdir=build mux4_tb --assert-level=error
```

El Verilog: qué compara cada mux.

```bash
ghdl --synth --std=08 --workdir=build --out=verilog mux4 | grep assign
```

**Resultado esperado** (extracto):

```text
mux4_tb.vhd:55:5:@90ns:(report note): mux4 y mux4_sel: 8 casos OK
simulation finished @90ns
  assign n2_o = sel == 2'b11;
  assign n3_o = n2_o ? d : n6_o;
  assign n5_o = sel == 2'b10;
  assign n6_o = n5_o ? c : n9_o;
  assign n8_o = sel == 2'b01;
  assign n9_o = n8_o ? b : a;
```

El testbench pasa y la cadena de `$mux` sale **en el otro orden**. Con condiciones que no se solapan
(cada una compara `sel` entero), el orden no cambia la función, solo el dibujo. En el paso 8 sí se
solapaban (`sel(1) = '1'` y `sel = "11"`), y por eso el orden rompía el circuito. Deja el fichero como
estaba (`git checkout -- mux4.vhd`).

**La otra versión en la placa.** Cambia en `placa.yaml` la línea `top: mux4` por `top: mux4_sel` y
arranca la placa. Predice qué verás en el esquema. → Se comporta igual y el esquema tiene un único
`$pmux`. Vuelve a poner `top: mux4`.

## Constrúyelo tú: tu propia ALU de 4 bits

**Qué está pasando:** el multiplexor del ejercicio elegía entre cuatro **entradas**. Una **ALU** (unidad
aritmético-lógica, el corazón de cualquier procesador) elige entre cuatro **operaciones**: calcula a la
vez la suma, la resta, el `and` y el `xor` de `a` y `b`, y `op` decide cuál sale por `y`. Ahora la
construyes tú: una [señal interna](../glosario/02-lenguaje-vhdl.md#senal-interna) por operación y un `with op select` al final. Con tu código decides
cuántos bits tiene cada resultado y dónde se amplía, que es donde se gana o se pierde el acarreo.

**Cómo se trabaja en cada paso:**

1. Lees para qué es el paso y qué hace el bloque.
2. Copias el bloque y lo pegas en el fichero, **debajo del comentario de ese paso** (`-- --- PASO N …`), en lugar de la línea `-- (pega aquí el bloque del paso N)`.
3. Guardas y vuelves a simular con los mismos comandos. La salida cambia paso a paso: cada vez fallan menos casos.

### 1 — Abrir el esqueleto y simularlo tal cual

**Para qué:** tener una línea base: ver que el esqueleto compila y qué dice el testbench cuando la ALU
aún no hace nada.

**Qué ocurre:** abres [`construye/M03-01-multiplexor/alu4.vhd`](../../construye/M03-01-multiplexor/alu4.vhd).
La entidad está completa (`a`, `b` de 4 bits, `op` de 2 bits, `y` de **5 bits**) y la arquitectura tiene
cuatro huecos: uno en la zona de declaraciones (antes de `begin`) y tres después. El testbench
[`alu4_tb.vhd`](../../construye/M03-01-multiplexor/alu4_tb.vhd) es la especificación: 11 casos, con el
acarreo de `15 + 1` y la resta `3 - 5 = 30`. Simulas sin tocar nada.

Desde la raíz del repositorio:

```bash
cd construye/M03-01-multiplexor
mkdir -p build
```

Analiza `alu4.vhd` y `alu4_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build alu4.vhd alu4_tb.vhd
```

Elabora `alu4_tb`:

```bash
ghdl -e --std=08 --workdir=build alu4_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build alu4_tb --assert-level=error --wave=build/wave.ghw
```

**Resultado esperado:**

```text
alu4_tb.vhd:38:7:@10ns:(assertion error): 7 + 8 (op=00): se esperaba y=15 (01111), pero el circuito da y=UUUUU
ghdl:error: assertion failed
ghdl:error: simulation failed
exit=1
```

**Cómo se lee:** `y` vale `UUUUU`: nadie la asigna, así que se queda en su valor inicial, *sin
inicializar*. El primer caso ya falla y `--assert-level=error` para la simulación ahí.

### 2 — Una señal interna por operación

**Para qué:** tener un cable para el resultado de cada operación, del mismo ancho que `y`.

**Qué ocurre:** pegas la declaración en la zona de declaraciones, antes de `begin`.

Pega debajo de `-- --- PASO 2`:

```vhdl
  -- Un resultado por operación, todos de 5 bits como y
  signal suma, resta, r_and, r_xor : unsigned(4 downto 0);
```

**Resultado esperado** (igual que antes):

```text
alu4_tb.vhd:38:7:@10ns:(assertion error): 7 + 8 (op=00): se esperaba y=15 (01111), pero el circuito da y=UUUUU
ghdl:error: assertion failed
ghdl:error: simulation failed
exit=1
```

**Cómo se lee:** declarar señales no conecta nada: compila, pero `y` sigue sin asignar. Las cuatro
señales comparten tipo porque se declaran juntas con comas: aquí es lo que quieres (ojo cuando no lo sea).

### 3 — Suma y resta

**Para qué:** calcular las dos operaciones aritméticas sin perder el acarreo.

**Qué ocurre:** pegas dos asignaciones concurrentes después de `begin`.

Pega debajo de `-- --- PASO 3`:

```vhdl
  -- resize ANTES de operar: a y b pasan a 5 bits y el acarreo cabe en el bit 4
  suma  <= resize(a, 5) + resize(b, 5);
  resta <= resize(a, 5) - resize(b, 5);   -- módulo 32: 3 - 5 = 30
```

**Resultado esperado** (sin cambios en la terminal):

```text
alu4_tb.vhd:38:7:@10ns:(assertion error): 7 + 8 (op=00): se esperaba y=15 (01111), pero el circuito da y=UUUUU
ghdl:error: assertion failed
ghdl:error: simulation failed
exit=1
```

**Cómo se lee:** `suma` ya vale 15 en el primer caso, pero `y` no está conectada a nada. Compruébalo en
Surfer: en **Scopes**, `alu4_tb` → `dut`, añade `suma` en **Unsigned**: vale 15 a 10 ns. Una señal
interna es un cable dentro de la caja; hasta que no llegue a una patilla, desde fuera no se ve.

### 4 — And y xor

**Para qué:** calcular las dos operaciones lógicas, bit a bit, con el mismo ancho que las demás.

**Qué ocurre:** pegas otras dos asignaciones.

Pega debajo de `-- --- PASO 4`:

```vhdl
  -- Bit a bit: el resultado tiene 4 bits; resize lo completa con un 0 delante
  r_and <= resize(a and b, 5);
  r_xor <= resize(a xor b, 5);
```

**Resultado esperado** (sin cambios):

```text
alu4_tb.vhd:38:7:@10ns:(assertion error): 7 + 8 (op=00): se esperaba y=15 (01111), pero el circuito da y=UUUUU
ghdl:error: assertion failed
ghdl:error: simulation failed
exit=1
```

**Cómo se lee:** las cuatro operaciones se están calculando **a la vez**, siempre: en hardware no hay
«solo calculo la que me piden». Falta el multiplexor que elige.

### 5 — El multiplexor de operaciones

**Para qué:** que `op` elija cuál de los cuatro resultados sale por `y`: la ALU es este `with … select`.

**Qué ocurre:** pegas la [asignación selectiva](../glosario/03-combinacional.md#asignacion-selectiva), la misma forma que `mux4_sel.vhd`.

Pega debajo de `-- --- PASO 5`:

```vhdl
  -- op elige cuál de los cuatro resultados sale
  with op select y <=
    suma  when "00",
    resta when "01",
    r_and when "10",
    r_xor when others;
```

**Resultado esperado:**

```text
alu4_tb.vhd:59:5:@120ns:(report note): alu4: 11 casos OK
simulation finished @120ns
exit=0
```

**Cómo se lee:** once casos en verde, incluidos `15 + 1 = 16` (el acarreo en el bit 4) y `3 - 5 = 30`
(la resta en 5 bits es módulo 32: -2 se escribe `11110`). Si quieres verla en la placa, la carpeta trae
su `placa.yaml`: `scripts/placa.sh construye/M03-01-multiplexor` desde la raíz; con `a = 9`, `b = 5` y
`op = 00`, `y` marca 14.

### 6 — Decide tú: ¿`resize` antes o después de sumar?

**Para qué:** ver con tus ojos por qué el `resize` va **antes** de operar.

**Qué ocurre:** antes de cambiar nada, predice qué dará `15 + 1`. Cambia la línea de la suma por
`suma  <= resize(a + b, 5);` (sumar en 4 bits y [ampliar](../glosario/03-combinacional.md#ancho-y-resize) después) y simula.

**Resultado esperado:**

```text
alu4_tb.vhd:38:7:@30ns:(assertion error): 15 + 1 (op=00): se esperaba y=16 (10000), pero el circuito da y=0 (00000)
ghdl:error: assertion failed
ghdl:error: simulation failed
exit=1
```

**Cómo se lee:** `a + b` con dos `unsigned` de 4 bits da un resultado de **4 bits**: `15 + 1` es `0000`,
y el acarreo se pierde **dentro** de la suma. Ampliar después solo añade un 0 delante. Los dos primeros
casos (`7 + 8` y `9 + 5`) pasaban porque no desbordan: por eso el testbench lleva un caso de acarreo.
Vuelve a poner `resize(a, 5) + resize(b, 5)`.

## Reto

### 1 — Cambia una operación, con la especificación primero

**La situación:** en tu ALU, `op = "11"` hace `xor`. El equipo que la va a usar pide que haga `or`
(para encender bits de una máscara). Un compañero propone cambiar la ALU y «ya se ajustará el testbench».
Tú vas a hacerlo al revés: el testbench es la especificación, así que primero cambia él.

**Qué haces:**

1. En `construye/M03-01-multiplexor/alu4_tb.vhd`, cambia los dos casos de `xor` por casos de `or`:
   `6 or 3 = 7` y `12 or 1 = 13`.
2. Simula **sin tocar la ALU** y comprueba que falla el caso de `or`.
3. Cambia tu `alu4.vhd` para que `op = "11"` haga `or` y vuelve a simular.

**Pistas:** el operador es `or` y funciona bit a bit sobre `unsigned` igual que `xor`. El nombre de la
señal interna conviene que diga lo que hace.

**Lo que buscas:** en el punto 2, un único fallo en `6 or 3 (op=11)`; en el punto 3, los 11 casos en verde.

<details>
<summary>Ver solución</summary>

Los dos casos nuevos del testbench:

```vhdl
    probar( 6,  3, "11", "or",        7);   -- 0110 or 0011 = 0111
    probar(12,  1, "11", "or",       13);   -- 1100 or 0001 = 1101
```

Con la ALU sin cambiar:

```text
alu4_tb.vhd:38:7:@100ns:(assertion error): 6 or 3 (op=11): se esperaba y=7 (00111), pero el circuito da y=5 (00101)
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

Los cambios en la ALU:

```vhdl
  signal suma, resta, r_and, r_or : unsigned(4 downto 0);
  ...
  r_or  <= resize(a or b, 5);
  ...
    r_or  when others;
```

```text
alu4_tb.vhd:59:5:@120ns:(report note): alu4: 11 casos OK
simulation finished @120ns
0
```

El fallo del punto 2 dice exactamente qué falta: el circuito da 5 (`xor`) donde el requisito pide 7
(`or`). Los casos de suma, resta y `and` siguen en verde: el cambio no ha roto nada más. **La regla:**
cuando cambia el requisito, cambia primero el testbench y míralo fallar; después el diseño.

</details>

## Errores frecuentes

| Síntoma | Causa probable | Cómo arreglarlo |
|---------|----------------|-----------------|
| `error: missing choice(s)` | Un `with … select` sin `when others` | Añade `when others` en la última opción |
| La salida se queda con el valor anterior y la síntesis dice `latch infered for net "y"` | Un `when … else` sin el último `else` | Termina siempre con `else <valor>;` |
| Falla un caso de `sel` que «debería» ir bien | Dos condiciones de `when … else` se solapan y la primera gana | Compara `sel` entero en cada condición, o usa `with … select` |
| `architecture "sim" of "mux4_tb" is obsoleted by entity "mux4"` | Has reanalizado solo el diseño | Reanaliza también el testbench (bloque de abajo) |
| `15 + 1` da 0 en la ALU | `resize` después de sumar: la suma ya era de 4 bits | `resize(a, 5) + resize(b, 5)` |
| `error: unexpected token 'signal' in a concurrent statement list` | Has pegado el bloque del paso 2 después de `begin`: la declaración `signal` va **antes** |  Pega el bloque del paso 2 en su hueco, en la zona de declaraciones |
| `port is already allocated` al arrancar la placa | Otra placa sigue abierta | `Ctrl+C` en su terminal |

```bash
# Reanaliza todo, en orden, cuando cambies un diseño
ghdl -a --std=08 --workdir=build mux4.vhd mux4_sel.vhd mux4_tb.vhd
```

## Conclusiones

### Qué es un multiplexor

Un conmutador: N entradas de datos, un selector de log₂(N) bits y una salida que copia la entrada
elegida. En VHDL se describe con una **asignación concurrente**, una sentencia siempre activa:

```text
when … else     →  cadena de $mux 2 a 1, con prioridad      (3 $mux en mux4)
with … select   →  un $pmux, sin prioridad, una fila por valor (1 $pmux en mux4_sel)
```

### Cómo debe ser

| Requisito | En el lab |
|-----------|-----------|
| Da un valor para **todas** las combinaciones del selector | Último `else` en `mux4`, `when others` en `mux4_sel` |
| Las condiciones no se solapan (o el orden es el que quieres) | Cada `when` compara `sel` entero |
| Probado con valores distintos en cada entrada | `3`, `5`, `A`, `C`: si pasa la equivocada, se ve |
| Las entradas no elegidas no influyen | Caso de 60 ns: `a`, `b`, `d` a 15 e `y` no se mueve |
| En aritmética, el ancho se decide antes de operar | `resize(a, 5) + resize(b, 5)` en la ALU |

### Dónde se rompe y cómo lo has detectado

| Fallo | Cómo lo has visto | Qué provoca |
|-------|-------------------|-------------|
| Sin `others` | `missing choice(s)` al analizar | No compila (el compilador te salva) |
| Sin último `else` | `sel=11: … pero mux4 da y=1010` y `latch infered` en la síntesis | Un latch: el circuito recuerda |
| Prioridad mal puesta | El mismo caso `sel=11` falla | `d` no sale nunca |
| `resize` después de sumar | `15 + 1 … da y=0` | Se pierde el acarreo |

### Cómo se perfecciona

Usando `with … select` cuando el circuito es una tabla y `when … else` cuando hay prioridad de verdad;
probando todas las entradas con valores distintos; mirando el esquema para saber qué hardware sale; y
dejando el ancho de cada operación decidido de forma explícita (`resize`) antes de operar.

### En una frase

> 🔑 Un multiplexor se describe con una sola asignación concurrente que tiene que dar un valor en
> **todos** los casos: si falta uno, ya no es combinacional.
