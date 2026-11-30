# Lab — Puertas y tablas de verdad

[← Página anterior](01-lab-simular-sin-placa.md) · [Siguiente página →](03-lab-simplificar-funciones.md)

En este lab practicas el **operador lógico y su [tabla de verdad](../glosario/01-diseno-digital.md#tabla-de-verdad)** con tres puertas básicas (AND, OR y
NOT) en una sola entidad, `puertas` (`ejercicios/M01-02-puertas-y-tablas-de-verdad/`). Un [testbench](../glosario/01-diseno-digital.md#testbench) recorre
la tabla de verdad completa y comprueba cada salida por separado; ves en [Yosys](../glosario/01-diseno-digital.md#yosys) qué celdas salen de cada
operador, rompes una puerta y la precedencia de los operadores, y escribes tú las otras cuatro: NAND, NOR,
XOR y XNOR.

### Objetivo

Comprender qué es un operador lógico y su tabla de verdad: cómo funciona, cómo debe ser, cómo se detectan
sus debilidades y cómo se mejora.

### Punto de partida

- Codespace del curso abierto, con la terminal en la raíz del repositorio (`/workspaces/vhdl-diseno-digital-101`).
- Ejercicio: `ejercicios/M01-02-puertas-y-tablas-de-verdad/`, con el diseño `puertas.vhd`, su testbench
  `puertas_tb.vhd` y `placa.yaml`.
- Para «Constrúyelo tú»: `construye/M01-02-puertas-y-tablas-de-verdad/`, con el esqueleto `puertas2.vhd` y su testbench.
- Si has tocado los ficheros antes, vuelve al estado de partida:

```bash
# Deshace tus cambios en las dos carpetas del lab
git checkout -- ejercicios/M01-02-puertas-y-tablas-de-verdad construye/M01-02-puertas-y-tablas-de-verdad
```

### Qué está pasando

Una [puerta lógica](../glosario/01-diseno-digital.md#puerta-logica) es el ladrillo de cualquier circuito digital: un sumador, un [multiplexor](../glosario/03-combinacional.md#multiplexor) o el
procesador de un teléfono son millones de puertas conectadas. En VHDL cada puerta es un **operador**
(`and`, `or`, `not`…) y su comportamiento completo cabe en una **tabla de verdad**: con dos entradas, cuatro
filas. Como la tabla es pequeña, el testbench puede probarla **entera**: no hay casos sin mirar.

| En un circuito real | En este lab |
|---------------------|-------------|
| Un chip de puertas (un 7408 tiene cuatro AND) o una [LUT](../glosario/01-diseno-digital.md#lut) de una FPGA | La entidad `puertas`, con tres salidas |
| La hoja de datos con la tabla de verdad | `puertas_tb.vhd`, con una fila por caso y una columna por salida |
| El esquema del circuito | El SVG que dibuja Yosys a partir del VHDL |
| Un interruptor y un LED por patilla | La [placa virtual](../glosario/01-diseno-digital.md#placa-virtual) |

### 1 — Entrar en la carpeta del ejercicio

Los comandos de [GHDL](../glosario/01-diseno-digital.md#ghdl) se lanzan dentro de la carpeta del ejercicio.

```bash
# Entra en la carpeta y mira qué hay
cd ejercicios/M01-02-puertas-y-tablas-de-verdad
ls
```

**Resultado esperado:**

```text
placa.yaml
puertas.vhd
puertas_tb.vhd
```

### 2 — Leer el testbench: la tabla de verdad

Abre [`puertas_tb.vhd`](../../ejercicios/M01-02-puertas-y-tablas-de-verdad/puertas_tb.vhd). La tabla de
verdad está al final, una fila por caso:

```vhdl
    --      a    b    and  or   not a
    probar('0', '0', '0', '0', '1');
    probar('0', '1', '0', '1', '1');
    probar('1', '0', '0', '1', '0');
    probar('1', '1', '1', '1', '0');
```

Y cada fila comprueba **cada salida por separado**, con su nombre:

```vhdl
    -- Comprueba UNA salida y, si no coincide, dice cuál, qué se esperaba y qué da el circuito
    procedure comprobar(nombre : string; obtenido, esperado : std_logic) is
    begin
      assert obtenido = esperado
        report "a=" & to_string(a) & " b=" & to_string(b)
             & ": se esperaba " & nombre & "=" & to_string(esperado)
             & " pero el circuito da " & nombre & "=" & to_string(obtenido)
        severity error;
    end procedure;

    -- Aplica un caso de la tabla, espera y comprueba las tres salidas
    procedure probar(va, vb, e_and, e_or, e_not : std_logic) is
    begin
      a <= va;
      b <= vb;
      wait for T;               -- el tiempo solo avanza con wait
      comprobar("y_and", y_and, e_and);
      comprobar("y_or",  y_or,  e_or);
      comprobar("y_not", y_not, e_not);
    end procedure;
```

Un `assert` por salida: si falla una puerta, el mensaje dice **cuál**, no solo «algo va mal». Fíjate en la
columna de NOT: depende solo de `a` (`1, 1, 0, 0`); `b` no interviene.

### 3 — Leer el diseño

Abre [`puertas.vhd`](../../ejercicios/M01-02-puertas-y-tablas-de-verdad/puertas.vhd):

```vhdl
entity puertas is
  port (
    a, b  : in  std_logic;      -- dos entradas de 1 bit
    y_and : out std_logic;      -- a AND b
    y_or  : out std_logic;      -- a OR b
    y_not : out std_logic       -- NOT a
  );
end entity puertas;

architecture rtl of puertas is
begin
  y_and <= a and b;             -- 1 solo si las dos valen 1
  y_or  <= a or b;              -- 1 si alguna vale 1
  y_not <= not a;               -- lo contrario de a
end architecture rtl;
```

Tres líneas, tres puertas. Cada una es una [asignación concurrente](../glosario/02-lenguaje-vhdl.md#asignacion-concurrente): las tres funcionan a la vez, siempre,
y el orden en que las escribas no cambia nada.

### 4 — Analizar

Crea la carpeta de trabajo y analiza de abajo arriba: el diseño y después el testbench.

```bash
# Crea la librería work y analiza diseño y testbench
mkdir -p build
ghdl -a --std=08 --workdir=build puertas.vhd puertas_tb.vhd
```

[Ficha de `ghdl -a`](../comandos-lab.md#ghdl-a)

**Resultado esperado:** ninguna salida.

### 5 — Elaborar y simular

Elabora el testbench y simula con `--assert-level=error` y las ondas.

Elabora a partir del testbench:

```bash
ghdl -e --std=08 --workdir=build puertas_tb
```

Simula: para con error si un assert falla y graba las ondas.

```bash
ghdl -r --std=08 --workdir=build puertas_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

[Ficha de `ghdl -e`](../comandos-lab.md#ghdl-e) · [Ficha de `ghdl -r`](../comandos-lab.md#ghdl-r)

**Resultado esperado:**

```text
puertas_tb.vhd:48:5:@50ns:(report note): puertas: 4 casos OK
simulation finished @50ns
0
```

Las tres puertas cumplen las cuatro filas: doce comprobaciones, ninguna ha fallado.

### 6 — Leer la tabla de verdad en las ondas

Abre las ondas y comprueba la tabla en el tiempo.

1. En el **Explorador**, abre `ejercicios/M01-02-puertas-y-tablas-de-verdad/build/wave.ghw` ([abrir](../surfer.md#abrir)).
2. En **Scopes**, haz clic en `puertas_tb`.
3. En **Variables**, añade `a`, `b`, `y_and`, `y_or` y `y_not` ([añadir señales](../surfer.md#anadir-senales)).
4. Pon el cursor dentro de cada tramo de 10 ns ([cursor](../surfer.md#cursores)).

**Resultado esperado:**

| Tramo | `a` | `b` | `y_and` | `y_or` | `y_not` |
|-------|:---:|:---:|:-------:|:------:|:-------:|
| 0–10 ns | 0 | 0 | 0 | 0 | 1 |
| 10–20 ns | 0 | 1 | 0 | 1 | 1 |
| 20–30 ns | 1 | 0 | 0 | 1 | 0 |
| 30–40 ns | 1 | 1 | 1 | 1 | 0 |
| 40–50 ns | 1 | 1 | 1 | 1 | 0 |

`y_not` es la onda de `a` invertida: cambia a los 20 ns, cuando cambia `a`, y no se inmuta a los 10 ns ni a
los 30 ns, cuando cambia `b`.

### 7 — Sintetizar: del VHDL al circuito

Ahora mira qué **hardware** sale del VHDL. `ghdl --synth` convierte el diseño (no el testbench) en una
netlist: una lista de puertas y cables, escrita en Verilog.

Sintetiza la entidad puertas a Verilog:

```bash
ghdl --synth --std=08 --workdir=build --out=verilog puertas > build/puertas.v
```

Muestra la netlist:

```bash
cat build/puertas.v
```

[Ficha de `ghdl --synth` + Yosys](../comandos-lab.md#ghdl-synth)

**Resultado esperado:**

```text
module puertas
  (input  a,
   input  b,
   output y_and,
   output y_or,
   output y_not);
  wire n3_o;
  wire n4_o;
  wire n5_o;
  assign y_and = n3_o;
  assign y_or = n4_o;
  assign y_not = n5_o;
  /* puertas.vhd:19:14  */
  assign n3_o = a & b;
  /* puertas.vhd:20:14  */
  assign n4_o = a | b;
  /* puertas.vhd:21:12  */
  assign n5_o = ~a;
endmodule
```

Cada operador de VHDL es una puerta: `and` → `&`, `or` → `|`, `not` → `~`. El comentario de encima de cada
`assign` dice de qué línea de `puertas.vhd` sale.

### 8 — Dibujar el esquema con Yosys

Yosys lee esa netlist y la dibuja como un esquema SVG.

```bash
# Dibuja el circuito: deja build/puertas.svg
yosys -q -p "read_verilog build/puertas.v; proc; opt; clean -purge; show -format svg -prefix build/puertas puertas"
```

**Resultado esperado:** ninguna salida en la terminal y un fichero nuevo, `build/puertas.svg`. Ábrelo en
el editor: tres celdas, `$and`, `$or` y `$not`, con `a` y `b` a la izquierda y las tres salidas a la
derecha. `b` solo llega a `$and` y `$or`: la NOT no lo usa.

`show` dibuja **celdas** (rectángulos con su operación), no los símbolos clásicos de las puertas; los
cables intermedios llevan los nombres del Verilog (`n3_o`), no los tuyos.

### 9 — Romper una puerta: la NOT de la entrada equivocada

Rompe el diseño con un error fácil de cometer: en `puertas.vhd`, línea 21, niega `b` en lugar de `a`.

```vhdl
  y_not <= not b;               -- ROTO a propósito: debería ser not a
```

Reanaliza, elabora y simula, primero **sin** `--assert-level=error` para ver todos los casos que fallan.

Reanaliza `puertas.vhd` y `puertas_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build puertas.vhd puertas_tb.vhd
```

Elabora `puertas_tb`:

```bash
ghdl -e --std=08 --workdir=build puertas_tb
```

Simula sin parar en el primer fallo, para ver todos:

```bash
ghdl -r --std=08 --workdir=build puertas_tb
```

**Resultado esperado:**

```text
puertas_tb.vhd:23:7:@20ns:(assertion error): a=0 b=1: se esperaba y_not=1 pero el circuito da y_not=0
puertas_tb.vhd:23:7:@30ns:(assertion error): a=1 b=0: se esperaba y_not=0 pero el circuito da y_not=1
puertas_tb.vhd:48:5:@50ns:(report note): puertas: 4 casos OK
simulation finished @50ns
0
```

Solo fallan dos de las cuatro filas: en `a=0 b=0` y `a=1 b=1`, `not a` y `not b` dan lo mismo. Si el
testbench hubiera probado solo esas dos, la puerta rota habría pasado. Por eso, cuando la tabla cabe, se
prueba **entera**. Y el mensaje dice qué salida falla (`y_not`), no solo el caso.

Con `--assert-level=error`, la simulación para en el primer fallo y sale con `1`:

```bash
# Simula como siempre: para en el primer fallo
ghdl -r --std=08 --workdir=build puertas_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

```text
puertas_tb.vhd:23:7:@20ns:(assertion error): a=0 b=1: se esperaba y_not=1 pero el circuito da y_not=0
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

El testbench es la especificación: se arregla el diseño.

```bash
# Devuelve puertas.vhd a su estado de partida
git checkout -- puertas.vhd
```

### 10 — Romper la precedencia: mezclar `and` y `or` sin paréntesis

En muchos lenguajes, `and` va antes que `or`: `a and b or a` se lee `(a and b) or a`. En VHDL no. En
`puertas.vhd`, línea 19, escribe esa expresión sin paréntesis:

```vhdl
  y_and <= a and b or a;        -- ROTO a propósito: and y or mezclados sin paréntesis
```

```bash
# Intenta analizar
ghdl -a --std=08 --workdir=build puertas.vhd puertas_tb.vhd
echo $?
```

**Resultado esperado:**

```text
puertas.vhd:19:20:error: only one type of logical operators may be used to combine relation
  y_and <= a and b or a;            -- 1 solo si las dos valen 1
                   ^
1
```

GHDL no adivina: en VHDL `and`, `or`, `nand`, `nor`, `xor` y `xnor` tienen **la misma prioridad** y no se
pueden mezclar sin paréntesis. El `^` señala el operador que no puede combinar. Ahora ponle los paréntesis
que en otro lenguaje serían implícitos:

```vhdl
  y_and <= (a and b) or a;      -- analiza, pero ¿es una AND?
```

Analiza `puertas.vhd` y `puertas_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build puertas.vhd puertas_tb.vhd
```

Elabora `puertas_tb`:

```bash
ghdl -e --std=08 --workdir=build puertas_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build puertas_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
puertas_tb.vhd:23:7:@30ns:(assertion error): a=1 b=0: se esperaba y_and=0 pero el circuito da y_and=1
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

Ya compila, pero no es una AND: por **absorción**, `(a and b) or a = a`, y con `a=1 b=0` da 1. Los paréntesis
deciden qué circuito describes. Deja el fichero como estaba:

```bash
# Devuelve puertas.vhd a su estado de partida
git checkout -- puertas.vhd
```

### 11 — Ver las puertas en la placa virtual

Con el testbench en verde, juega con las tres puertas. Vuelve a la raíz del repositorio y abre la placa.

```bash
# Vuelve a la raíz y monta puertas en la placa virtual
cd /workspaces/vhdl-diseno-digital-101
scripts/placa.sh ejercicios/M01-02-puertas-y-tablas-de-verdad
```

[Ficha de `scripts/placa.sh`](../comandos-lab.md#placa-sh)

**Resultado esperado** (última línea):

```text
     0.00ns INFO     cocotb.puertas                     Placa virtual de 'puertas' en http://localhost:8080  (Ctrl+C para parar)
```

Si no se abre sola: pestaña **PUERTOS** (PORTS) → puerto **8080** → **Abrir en el navegador**. Recorre la tabla de verdad
con los interruptores de **ENTRADAS**:

| Mueves | `y_and` | `y_or` | `y_not` |
|--------|:-------:|:------:|:-------:|
| Al abrir (`a=0 b=0`) | apagado | apagado | **encendido** |
| Sube `a` | apagado | encendido | apagado |
| Sube `b` | encendido | encendido | apagado |
| Baja `a` | apagado | encendido | encendido |
| Baja `b` | apagado | apagado | encendido |

En el **Esquema sintetizado (Yosys)** de la página están las mismas tres celdas del paso 8. `Ctrl+C` para
terminar.

## Comprueba tu entendimiento

**Una salida, un mensaje**
Cambia `y_or <= a or b;` por `y_or <= a and b;` y simula con `--assert-level=error`.
→ `a=0 b=1: se esperaba y_or=1 pero el circuito da y_or=0` y código `1`: el mensaje nombra la puerta.
Vuelve con `git checkout -- puertas.vhd`.

**La línea de VHDL de cada puerta**
En `build/puertas.v`, busca el comentario que hay sobre `assign n5_o = ~a;`.
→ `/* puertas.vhd:21:12 */`: la línea 21 de `puertas.vhd`, la de `y_not`.

**Sin paréntesis no hay circuito**
Escribe en cualquier salida una expresión con `and` y `or` sin paréntesis y analiza.
→ `only one type of logical operators may be used to combine relation` y código `1`.

## Experimenta

Cambia la OR por una XOR (`y_or <= a xor b;`). Antes de simular, mira las dos columnas en la
[tabla de puertas](00-sistemas-digitales.md#puertas-lógicas) y predice: ¿en cuántas filas fallará el
testbench, y en cuál?

Reanaliza `puertas.vhd` y `puertas_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build puertas.vhd puertas_tb.vhd
```

Elabora `puertas_tb`:

```bash
ghdl -e --std=08 --workdir=build puertas_tb
```

Simula:

```bash
ghdl -r --std=08 --workdir=build puertas_tb
```

```text
puertas_tb.vhd:23:7:@40ns:(assertion error): a=1 b=1: se esperaba y_or=1 pero el circuito da y_or=0
puertas_tb.vhd:48:5:@50ns:(report note): puertas: 4 casos OK
simulation finished @50ns
0
```

Una sola fila: OR y XOR solo se diferencian cuando las dos entradas valen 1. Una prueba que no llegara a
`a=1 b=1` no distinguiría las dos puertas. Vuelve con `git checkout -- puertas.vhd`.

## Constrúyelo tú: tu propio puertas2

**Qué está pasando:** en los pasos has leído y roto un diseño que ya funcionaba. Ahora escribes tú las
otras cuatro puertas de dos entradas, NAND, NOR, XOR y XNOR, en la entidad `puertas2`. La [entity](../glosario/02-lenguaje-vhdl.md#entity) ya está
completa y el testbench `puertas2_tb.vhd` es la especificación: prueba las cuatro salidas en los cuatro
casos. Tú decides cómo se escribe cada puerta; el testbench dice si es la correcta.

**Cómo se trabaja en cada paso:**

1. Lees para qué es el paso y qué hace el bloque.
2. Copias el bloque y lo pegas en el fichero, **debajo del comentario de ese paso** (`-- --- PASO N …`), en lugar de la línea `-- (pega aquí el bloque del paso N)`.
3. Guardas y vuelves a simular con los mismos comandos. La salida cambia paso a paso: cada vez fallan menos casos.

### 1 — Abrir el esqueleto y simularlo tal cual

**Para qué:** tener la línea base: un diseño que analiza pero aún no hace nada.

**Qué ocurre:** abres [`construye/M01-02-puertas-y-tablas-de-verdad/puertas2.vhd`](../../construye/M01-02-puertas-y-tablas-de-verdad/puertas2.vhd).
Tiene la entity completa (`a`, `b` y las cuatro salidas), la [architecture](../glosario/02-lenguaje-vhdl.md#architecture) vacía y un hueco por puerta.
Lo simulas sin tocar nada.

Desde la raíz del repositorio: entra en la carpeta de tu pieza; crea la carpeta de trabajo `build/`.

```bash
cd /workspaces/vhdl-diseno-digital-101/construye/M01-02-puertas-y-tablas-de-verdad
mkdir -p build
```

Analiza `puertas2.vhd` y `puertas2_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build puertas2.vhd puertas2_tb.vhd
```

Elabora `puertas2_tb`:

```bash
ghdl -e --std=08 --workdir=build puertas2_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build puertas2_tb --assert-level=error --wave=build/wave.ghw
```

**Resultado esperado:**

```text
puertas2_tb.vhd:24:7:@10ns:(assertion error): a=0 b=0: se esperaba y_nand=1 pero el circuito da y_nand=U
ghdl:error: assertion failed
ghdl:error: simulation failed
```

**Cómo se lee:** `U` es el valor de una salida que nadie asigna (*uninitialized*). La primera
comprobación del primer caso ya falla: `y_nand` no está conectada a nada.

### 2 — NAND

**Para qué:** que `y_nand` valga 0 solo cuando las dos entradas valen 1.

**Qué ocurre:** pegas una línea y simulas con los mismos comandos del paso 1.

Pega debajo de `-- --- PASO 2`:

```vhdl
  y_nand <= a nand b;          -- 0 solo si las dos valen 1
```

**Resultado esperado:**

```text
puertas2_tb.vhd:24:7:@10ns:(assertion error): a=0 b=0: se esperaba y_nor=1 pero el circuito da y_nor=U
ghdl:error: assertion failed
ghdl:error: simulation failed
```

**Cómo se lee:** el fallo ya no es de `y_nand`: su comprobación pasa en `a=0 b=0` y la siguiente que falla
es `y_nor`, todavía sin asignar. `nand` es un operador de VHDL: `a nand b` es lo mismo que `not (a and b)`.

### 3 — NOR

**Para qué:** que `y_nor` valga 1 solo cuando las dos entradas valen 0.

**Qué ocurre:** pegas una línea y simulas.

Pega debajo de `-- --- PASO 3`:

```vhdl
  y_nor  <= a nor b;           -- 1 solo si las dos valen 0
```

**Resultado esperado:**

```text
puertas2_tb.vhd:24:7:@10ns:(assertion error): a=0 b=0: se esperaba y_xor=0 pero el circuito da y_xor=U
ghdl:error: assertion failed
ghdl:error: simulation failed
```

**Cómo se lee:** NAND y NOR pasan su primera comprobación; el testbench avanza hasta la tercera salida.
Como para en el primer fallo, la salida siempre señala la primera puerta que falta.

### 4 — XOR

**Para qué:** que `y_xor` valga 1 cuando las entradas son distintas.

**Qué ocurre:** pegas una línea y simulas.

Pega debajo de `-- --- PASO 4`:

```vhdl
  y_xor  <= a xor b;           -- 1 si son distintas
```

**Resultado esperado:**

```text
puertas2_tb.vhd:24:7:@10ns:(assertion error): a=0 b=0: se esperaba y_xnor=1 pero el circuito da y_xnor=U
ghdl:error: assertion failed
ghdl:error: simulation failed
```

**Cómo se lee:** solo queda `y_xnor`. El fallo sigue en `@10ns`, el primer caso: hasta que todas las
salidas estén asignadas, el testbench no pasa de la primera fila.

### 5 — XNOR

**Para qué:** que `y_xnor` valga 1 cuando las entradas son iguales, y terminar la pieza.

**Qué ocurre:** pegas la última línea y simulas.

Pega debajo de `-- --- PASO 5`:

```vhdl
  y_xnor <= a xnor b;          -- 1 si son iguales
```

**Resultado esperado:**

```text
puertas2_tb.vhd:50:5:@50ns:(report note): puertas2: 4 casos OK
simulation finished @50ns
```

**Cómo se lee:** las cuatro puertas cumplen los cuatro casos: dieciséis comprobaciones. Puedes verla en la
placa con `scripts/placa.sh construye/M01-02-puertas-y-tablas-de-verdad` desde la raíz del repositorio.
Cuatro líneas, y cada una es un operador: en VHDL las siete puertas de la
[tabla de teoría](00-sistemas-digitales.md#puertas-lógicas) tienen operador propio.

## Reto

### 1 — Una XOR sin el operador `xor`

**La situación:** un compañero dice que `xor` «es azúcar» y que cualquier puerta se puede escribir con
`and`, `or` y `not`. Tienes un testbench que comprueba la XOR en los cuatro casos: úsalo para demostrarlo.

**Qué haces:** en tu `puertas2.vhd` (con los cinco pasos hechos), cambia la línea del paso 4 por una
expresión con solo `and`, `or` y `not` que valga 1 cuando `a` y `b` son distintas. Simula con los comandos
del paso 1 de «Constrúyelo tú».

**Pistas:** «distintas» son dos filas de la tabla: `a=1 b=0` y `a=0 b=1`. Cada fila es un término AND
(`a and not b`); la función es el OR de los dos. Recuerda qué pasa en VHDL al mezclar `and` y `or`.

**Lo que buscas:** «puertas2: 4 casos OK» con el mismo testbench, sin `xor` en la línea de `y_xor`.

<details>
<summary>Ver solución</summary>

El primer intento natural, sin paréntesis:

```vhdl
  y_xor  <= a and not b or not a and b;   -- XOR sin el operador xor
```

```text
puertas2.vhd:31:25:error: only one type of logical operators may be used to combine relation
  y_xor  <= a and not b or not a and b;   -- XOR sin el operador xor
                        ^
puertas2.vhd:31:34:error: only one type of logical operators may be used to combine relation
  y_xor  <= a and not b or not a and b;   -- XOR sin el operador xor
                                 ^
```

(la línea y la columna pueden cambiar según cómo hayas sangrado el fichero). Con paréntesis:

```vhdl
  y_xor  <= (a and not b) or (not a and b);   -- XOR sin el operador xor
```

```text
puertas2_tb.vhd:50:5:@50ns:(report note): puertas2: 4 casos OK
simulation finished @50ns
```

El mismo testbench da por buena la nueva XOR: para la especificación, dos descripciones con la misma tabla
de verdad son **el mismo circuito**. `not` no necesita paréntesis (va antes que `and`), pero `and` y `or`
sí. En una FPGA las dos versiones acabarían en la misma LUT. Vuelve a dejar `a xor b`, que se lee mejor.

**La regla:** cualquier función se escribe con `and`, `or` y `not` (un término por fila que vale 1); el
testbench, no el aspecto de la expresión, decide si dos descripciones son [equivalentes](../glosario/01-diseno-digital.md#equivalencia).

</details>

## Errores frecuentes

| Síntoma | Causa probable | Cómo arreglarlo |
|---------|----------------|-----------------|
| `only one type of logical operators may be used to combine relation` | `and` y `or` (u otros) mezclados sin paréntesis | Paréntesis en cada grupo: `(a and b) or c` |
| `a=0 b=0: se esperaba y_nand=1 pero el circuito da y_nand=0` | Has escrito `not a and b`, que es `(not a) and b`, no un NAND | `a nand b` o `not (a and b)` |
| `se esperaba y_not=…` solo en `a=0 b=1` y `a=1 b=0` | La NOT niega `b` en vez de `a` | `y_not <= not a;` |
| `se esperaba y_nand=1 pero el circuito da y_nand=U` (u otra salida) | Esa salida no está asignada: el bloque no se ha pegado o se ha pegado en otro hueco | Pega cada bloque debajo de su `-- --- PASO N` |
| `unit "puertas2" not found in library "work"` | Has analizado el testbench antes que el diseño | `ghdl -a … puertas2.vhd puertas2_tb.vhd`, en ese orden |
| `build/puertas.svg` no aparece | Yosys se ha lanzado antes de `ghdl --synth`, o fuera de la carpeta | Lanza los dos en la carpeta del ejercicio (bloque de abajo) |

```bash
# En la carpeta del ejercicio: netlist y esquema, en este orden
ghdl --synth --std=08 --workdir=build --out=verilog puertas > build/puertas.v
yosys -q -p "read_verilog build/puertas.v; proc; opt; clean -purge; show -format svg -prefix build/puertas puertas"
```

## Conclusiones

### Qué es un operador lógico y su tabla de verdad

Un operador lógico de VHDL (`and`, `or`, `not`, `nand`, `nor`, `xor`, `xnor`) describe una puerta, y su tabla
de verdad dice qué da en cada combinación de entradas. Con dos entradas son cuatro filas: el testbench las
prueba todas, y la [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) convierte cada operador en una celda (`$and`, `$or`, `$not`).

```text
VHDL                    netlist (ghdl --synth)       esquema (Yosys)
y_and <= a and b;  ──►  assign n3_o = a & b;   ──►   [$and]
y_or  <= a or b;   ──►  assign n4_o = a | b;   ──►   [$or]
y_not <= not a;    ──►  assign n5_o = ~a;      ──►   [$not]
```

### Cómo debe ser

| Requisito | En el lab |
|-----------|-----------|
| La tabla de verdad, completa | 4 filas en `puertas_tb.vhd` y en `puertas2_tb.vhd` |
| Un `assert` por salida, con su nombre | `se esperaba y_not=1 pero el circuito da y_not=0` |
| Paréntesis al mezclar operadores | `(a and not b) or (not a and b)` |
| Cada puerta, una asignación concurrente | Tres líneas en `puertas`, cuatro en `puertas2` |

### Dónde se rompe y cómo lo has detectado

| Fallo | Cómo lo has visto | Qué provoca |
|-------|-------------------|-------------|
| `not b` en lugar de `not a` | Fallan 2 de 4 filas (`a=0 b=1`, `a=1 b=0`) | Una puerta que acierta la mitad de las veces |
| `and` y `or` sin paréntesis | Error de análisis con `^` bajo el operador | No compila |
| `(a and b) or a` creyendo que es una AND | `a=1 b=0: se esperaba y_and=0` | Por absorción, es solo `a` |
| `xor` en lugar de `or` | Falla solo `a=1 b=1` | Una prueba parcial no lo vería |
| Salida sin asignar | `… pero el circuito da y_nand=U` | Salida indefinida |

### Cómo se perfecciona

Probando siempre la tabla completa cuando cabe (2 entradas = 4 casos; 8 entradas = 256, aún es poco),
comprobando cada salida con su propio mensaje y mirando el esquema para confirmar que el circuito es el
que querías describir. En M06 los testbenches recorren tablas grandes con bucles y un [modelo de referencia](../glosario/06-simulacion.md#modelo-de-referencia).

### En una frase

> 🔑 Cada operador lógico es una puerta y su tabla de verdad es su especificación completa: si cabe, el
> testbench la prueba entera, porque un error puede esconderse en una sola fila.
