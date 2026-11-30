# Lab — Simplificar funciones

[← Página anterior](02-lab-puertas-y-tablas-de-verdad.md) · [Siguiente página →](../M02-introduccion-vhdl/README.md)

En este lab practicas la **simplificación de funciones lógicas ([Karnaugh](../glosario/01-diseno-digital.md#mapa-de-karnaugh)) y la [equivalencia](../glosario/01-diseno-digital.md#equivalencia)** con la
función **mayoría de 3** (vale 1 si al menos dos de sus tres entradas valen 1), escrita de dos formas en
`ejercicios/M01-03-simplificar-funciones/`: la canónica, con un término por fila de la tabla, y la
simplificada por Karnaugh. Un [testbench exhaustivo](../glosario/01-diseno-digital.md#barrido-exhaustivo) demuestra que son el mismo circuito, [Yosys](../glosario/01-diseno-digital.md#yosys) cuenta sus
celdas, rompes un grupo del mapa para ver qué fila lo delata y simplificas tú una función de 4 variables.

### Objetivo

Comprender qué es la simplificación de funciones lógicas (Karnaugh) y la equivalencia: cómo funciona, cómo
debe ser, cómo se detectan sus debilidades y cómo se mejora.

### Punto de partida

- Codespace del curso abierto, con la terminal en la raíz del repositorio (`/workspaces/vhdl-diseno-digital-101`).
- Ejercicio: `ejercicios/M01-03-simplificar-funciones/`, con `mayoria_canonica.vhd`, `mayoria_simple.vhd`,
  el [testbench](../glosario/01-diseno-digital.md#testbench) `mayoria_tb.vhd` y `placa.yaml`.
- Para «Constrúyelo tú»: `construye/M01-03-simplificar-funciones/`, con el esqueleto `funcion4.vhd` y su testbench.
- Si has tocado los ficheros antes, vuelve al estado de partida:

```bash
# Deshace tus cambios en las dos carpetas del lab
git checkout -- ejercicios/M01-03-simplificar-funciones construye/M01-03-simplificar-funciones
```

### Qué está pasando

Una función lógica se puede escribir de muchas formas. La más directa sale de la [tabla de verdad](../glosario/01-diseno-digital.md#tabla-de-verdad): un
término AND por cada fila que vale 1, todos unidos con OR (la **[forma canónica](../glosario/01-diseno-digital.md#forma-canonica)** o suma de minterms). Es
correcta por construcción, pero larga. **Simplificar** es encontrar una expresión más corta con la misma
tabla; el **mapa de Karnaugh** es la forma de hacerlo a mano. La pregunta de ingeniería es otra: ¿cómo
sabes que la versión corta hace **exactamente** lo mismo? Con 3 entradas hay solo 8 casos: el testbench
los prueba todos.

| En un circuito real | En este lab |
|---------------------|-------------|
| Votación de tres sensores redundantes («dos de tres») o el acarreo de un sumador | La función mayoría `m(a, b, c)` |
| La especificación escrita como tabla | Las 8 filas de `mayoria_tb.vhd` |
| La versión que sale directamente de la tabla | `mayoria_canonica.vhd` |
| La versión optimizada a mano | `mayoria_simple.vhd` |
| La prueba de que optimizar no ha cambiado nada | Un testbench exhaustivo que compara las dos |

La mayoría es, además, el acarreo de salida (`cout`) de un sumador completo: hay acarreo cuando al menos
dos de los tres bits (`a`, `b` y el acarreo de entrada) valen 1. Lo verás en M02.

### 1 — Entrar en la carpeta del ejercicio

```bash
# Entra en la carpeta y mira qué hay
cd ejercicios/M01-03-simplificar-funciones
ls
```

**Resultado esperado:**

```text
mayoria_canonica.vhd
mayoria_simple.vhd
mayoria_tb.vhd
placa.yaml
```

Dos diseños de la misma función y un solo testbench para los dos.

### 2 — Leer el testbench: la tabla y la equivalencia

Abre [`mayoria_tb.vhd`](../../ejercicios/M01-03-simplificar-funciones/mayoria_tb.vhd). [Instancia](../glosario/07-buenas-practicas.md#instancia) las **dos**
versiones con las mismas entradas:

```vhdl
  canonica: entity work.mayoria_canonica port map (a => a, b => b, c => c, m => m_canonica);
  simple:   entity work.mayoria_simple   port map (a => a, b => b, c => c, m => m_simple);
```

Recorre las 8 filas (todas las combinaciones de tres bits) con el número de unos de cada una:

```vhdl
    --      a    b    c    m     (cuántos unos)
    probar('0', '0', '0', '0');  -- 0
    probar('0', '0', '1', '0');  -- 1
    probar('0', '1', '0', '0');  -- 1
    probar('0', '1', '1', '1');  -- 2
    probar('1', '0', '0', '0');  -- 1
    probar('1', '0', '1', '1');  -- 2
    probar('1', '1', '0', '1');  -- 2
    probar('1', '1', '1', '1');  -- 3
```

Y en cada fila hace tres comprobaciones: la canónica contra la tabla, la simplificada contra la tabla y
las dos entre sí:

```vhdl
      assert m_canonica = esperado
        report caso & ": se esperaba m=" & to_string(esperado)
             & " pero mayoria_canonica da m=" & to_string(m_canonica)
        severity error;
      assert m_simple = esperado
        report caso & ": se esperaba m=" & to_string(esperado)
             & " pero mayoria_simple da m=" & to_string(m_simple)
        severity error;
      assert m_canonica = m_simple
        report caso & ": las dos versiones no coinciden (canonica="
             & to_string(m_canonica) & ", simple=" & to_string(m_simple) & ")"
        severity error;
```

**Exhaustivo** quiere decir que no queda ninguna combinación sin probar. Si las dos versiones coinciden
con la tabla en las 8 filas, son la misma función: no hay ninguna otra entrada posible en la que puedan
diferenciarse.

### 3 — Leer la forma canónica

Abre [`mayoria_canonica.vhd`](../../ejercicios/M01-03-simplificar-funciones/mayoria_canonica.vhd). Las filas
que valen 1 son la 3, 5, 6 y 7 (011, 101, 110, 111); cada una da un término AND con las tres variables,
negada la que vale 0:

```vhdl
  m <= (not a and     b and     c)    -- fila 011
    or (    a and not b and     c)    -- fila 101
    or (    a and     b and not c)    -- fila 110
    or (    a and     b and     c);   -- fila 111
```

Cuatro términos de tres variables: `m = a'bc + ab'c + abc' + abc`. Cada término vale 1 en una sola fila; el
OR de los cuatro vale 1 justo en esas cuatro filas.

### 4 — Leer la forma simplificada y su mapa de Karnaugh

Abre [`mayoria_simple.vhd`](../../ejercicios/M01-03-simplificar-funciones/mayoria_simple.vhd):

```vhdl
  m <= (a and b) or (a and c) or (b and c);
```

Sale del mapa de Karnaugh de la mayoría (`a` en filas, `bc` en columnas en orden Gray; el número pequeño
es la fila de la tabla):

```text
               bc
           00     01     11     10
         ┌──────┬──────┬──────┬──────┐
  a = 0  │ 0  0 │ 0  1 │ 1  3 │ 0  2 │
         ├──────┼──────┼──────┼──────┤
  a = 1  │ 0  4 │ 1  5 │ 1  7 │ 1  6 │
         └──────┴──────┴──────┴──────┘

  grupo filas 3 y 7  (columna 11, cambia a)      -> bc
  grupo filas 5 y 7  (a = 1, cambia b)           -> ac
  grupo filas 7 y 6  (a = 1, cambia c)           -> ab
```

Tres grupos de dos, que comparten la casilla 7 (un uno puede estar en varios grupos). Cada grupo de dos
quita una variable: `m = ab + ac + bc`. De cuatro términos de tres variables a tres de dos.

### 5 — Analizar las dos versiones y el testbench

Analiza de abajo arriba: los dos diseños y, al final, el testbench que los usa.

```bash
# Crea la librería work y analiza los tres ficheros
mkdir -p build
ghdl -a --std=08 --workdir=build mayoria_canonica.vhd mayoria_simple.vhd mayoria_tb.vhd
```

[Ficha de `ghdl -a`](../comandos-lab.md#ghdl-a)

**Resultado esperado:** ninguna salida.

### 6 — Elaborar y simular

Elabora `mayoria_tb`:

```bash
ghdl -e --std=08 --workdir=build mayoria_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build mayoria_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

[Ficha de `ghdl -e`](../comandos-lab.md#ghdl-e) · [Ficha de `ghdl -r`](../comandos-lab.md#ghdl-r)

**Resultado esperado:**

```text
mayoria_tb.vhd:53:5:@90ns:(report note): mayoria: 8 casos OK (canonica = simple = tabla)
simulation finished @90ns
0
```

Ocho filas, tres comprobaciones por fila, ninguna falla: las dos expresiones son la misma función.

### 7 — Ver las dos versiones en las ondas

1. Abre `ejercicios/M01-03-simplificar-funciones/build/wave.ghw` en [Surfer](../glosario/01-diseno-digital.md#surfer) ([abrir](../surfer.md#abrir)).
2. En **Scopes**, haz clic en `mayoria_tb`.
3. En **Variables**, añade `a`, `b`, `c`, `m_canonica` y `m_simple` ([añadir señales](../surfer.md#anadir-senales)).

**Resultado esperado:** `a`, `b` y `c` cuentan en binario de `000` a `111`, un valor cada 10 ns. `m_canonica`
y `m_simple` son **la misma onda**: a 0 de 0 a 30 ns, a 1 de 30 a 40 ns (fila 011), a 0 de 40 a 50 ns
(fila 100) y a 1 de 50 ns hasta el final (filas 101, 110 y 111).

### 8 — Sintetizar las dos versiones

Mira qué circuito sale de cada una. Primero, la netlist de la simplificada.

Netlist de las dos versiones:

```bash
ghdl --synth --std=08 --workdir=build --out=verilog mayoria_canonica > build/mayoria_canonica.v
ghdl --synth --std=08 --workdir=build --out=verilog mayoria_simple > build/mayoria_simple.v
```

Muestra la de la versión simplificada:

```bash
cat build/mayoria_simple.v
```

[Ficha de `ghdl --synth` + Yosys](../comandos-lab.md#ghdl-synth)

**Resultado esperado:**

```text
module mayoria_simple
  (input  a,
   input  b,
   input  c,
   output m);
  wire n1_o;
  wire n2_o;
  wire n3_o;
  wire n4_o;
  wire n5_o;
  assign m = n5_o;
  /* mayoria_simple.vhd:17:11  */
  assign n1_o = a & b;
  /* mayoria_simple.vhd:17:24  */
  assign n2_o = a & c;
  /* mayoria_simple.vhd:17:18  */
  assign n3_o = n1_o | n2_o;
  /* mayoria_simple.vhd:17:37  */
  assign n4_o = b & c;
  /* mayoria_simple.vhd:17:31  */
  assign n5_o = n3_o | n4_o;
endmodule
```

Tres AND y dos OR, exactamente lo que dice la expresión. `build/mayoria_canonica.v` es bastante más largo:
abre el fichero y verás catorce `assign`, con sus `~a`, `~b` y `~c`.

### 9 — Contar las celdas de cada esquema

Yosys puede dibujar cada versión y, además, contar sus celdas con `stat`.

Dibuja los dos esquemas (`build/mayoria_canonica.svg` y `build/mayoria_simple.svg`):

```bash
yosys -q -p "read_verilog build/mayoria_canonica.v; proc; opt; clean -purge; show -format svg -prefix build/mayoria_canonica mayoria_canonica"
yosys -q -p "read_verilog build/mayoria_simple.v; proc; opt; clean -purge; show -format svg -prefix build/mayoria_simple mayoria_simple"
```

Cuenta las celdas de cada una tras la misma optimización:

```bash
yosys -q -p "read_verilog build/mayoria_canonica.v; proc; opt; clean -purge; tee -o /dev/stdout stat" | grep -A3 "Number of cells"
yosys -q -p "read_verilog build/mayoria_simple.v; proc; opt; clean -purge; tee -o /dev/stdout stat" | grep -A3 "Number of cells"
```

**Resultado esperado:**

```text
   Number of cells:                 13
     $and                            7
     $not                            3
     $or                             3
   Number of cells:                  5
     $and                            3
     $or                             2
```

| Versión | Términos | Celdas en el esquema |
|---------|----------|----------------------|
| Canónica | 4 de tres variables | 13: 7 `$and`, 3 `$not`, 3 `$or` |
| Simplificada | 3 de dos variables | 5: 3 `$and`, 2 `$or` |

Abre los dos SVG en el editor: el de la canónica tiene tres `$not` a la entrada y una cadena de AND por
término; el de la simplificada, tres AND en paralelo y dos OR. La canónica tiene 14 `assign` en el Verilog
pero 13 celdas en el esquema: `opt` ha visto que `a & b` se calculaba dos veces (filas 110 y 111) y ha
dejado una. Es lo único que ha simplificado: `opt` **no** busca la expresión mínima, así que lo que
dibuja `show` es casi tal cual lo que escribiste. En [Investiga](#investiga) verás qué pasa con la
[síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) completa para una FPGA.

### 10 — Romper la simplificación: un grupo de Karnaugh olvidado

El error típico al simplificar a mano es dejarse un grupo. En `mayoria_simple.vhd`, quita el término `ac`:

```vhdl
  m <= (a and b) or (b and c);        -- ROTO a propósito: falta el grupo ac
```

Simula primero **sin** `--assert-level=error`, para ver todos los mensajes.

Reanaliza `mayoria_canonica.vhd`, `mayoria_simple.vhd` y `mayoria_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build mayoria_canonica.vhd mayoria_simple.vhd mayoria_tb.vhd
```

Elabora `mayoria_tb`:

```bash
ghdl -e --std=08 --workdir=build mayoria_tb
```

Simula:

```bash
ghdl -r --std=08 --workdir=build mayoria_tb
```

**Resultado esperado:**

```text
mayoria_tb.vhd:32:7:@60ns:(assertion error): a=1 b=0 c=1: se esperaba m=1 pero mayoria_simple da m=0
mayoria_tb.vhd:36:7:@60ns:(assertion error): a=1 b=0 c=1: las dos versiones no coinciden (canonica=1, simple=0)
mayoria_tb.vhd:53:5:@90ns:(report note): mayoria: 8 casos OK (canonica = simple = tabla)
simulation finished @90ns
0
```

Una sola fila de ocho lo delata: `a=1 b=0 c=1`, la fila 5, la casilla que solo cubría el grupo `ac`. Las
otras siete dan bien, porque `ab` y `bc` cubren el resto de unos. Un testbench que probara «algunos
casos» tenía siete de ocho posibilidades de no verlo. Fíjate también en la última línea: el `report` de
«8 casos OK» se escribe siempre; lo que manda es el [código de salida](../glosario/06-simulacion.md#assert-level) con `--assert-level=error`:

```bash
# Simula como siempre
ghdl -r --std=08 --workdir=build mayoria_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

```text
mayoria_tb.vhd:32:7:@60ns:(assertion error): a=1 b=0 c=1: se esperaba m=1 pero mayoria_simple da m=0
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

```bash
# Devuelve la versión simplificada a su estado de partida
git checkout -- mayoria_simple.vhd
```

### 11 — Romper la expresión: sin paréntesis

Escrita «como en el papel», `ab + ac + bc` sería `a and b or a and c or b and c`. Pruébalo en `mayoria_simple.vhd`:

```vhdl
  m <= a and b or a and c or b and c;   -- ROTO a propósito: sin paréntesis
```

```bash
# Intenta analizar
ghdl -a --std=08 --workdir=build mayoria_canonica.vhd mayoria_simple.vhd mayoria_tb.vhd
echo $?
```

**Resultado esperado:**

```text
mayoria_simple.vhd:17:16:error: only one type of logical operators may be used to combine relation
  m <= a and b or a and c or b and c;
               ^
mayoria_simple.vhd:17:21:error: only one type of logical operators may be used to combine relation
  m <= a and b or a and c or b and c;
                    ^
mayoria_simple.vhd:17:27:error: only one type of logical operators may be used to combine relation
  m <= a and b or a and c or b and c;
                          ^
mayoria_simple.vhd:17:32:error: only one type of logical operators may be used to combine relation
  m <= a and b or a and c or b and c;
                               ^
1
```

Un error por cada cambio de operador. En VHDL la suma de productos se escribe con un paréntesis por
término, como en la forma canónica del paso 3.

```bash
# Devuelve la versión simplificada a su estado de partida
git checkout -- mayoria_simple.vhd
```

### 12 — Votar con tres interruptores en la placa virtual

La placa monta `mayoria_simple` (`top` en `placa.yaml`). Desde la raíz del repositorio:

```bash
# Vuelve a la raíz y monta la mayoría en la placa virtual
cd /workspaces/vhdl-diseno-digital-101
scripts/placa.sh ejercicios/M01-03-simplificar-funciones
```

[Ficha de `scripts/placa.sh`](../comandos-lab.md#placa-sh)

**Resultado esperado** (última línea):

```text
     0.00ns INFO     cocotb.mayoria_simple              Placa virtual de 'mayoria_simple' en http://localhost:8080  (Ctrl+C para parar)
```

En la página (**PUERTOS** (PORTS) → 8080 → **Abrir en el navegador** si no se abre sola):

| Mueves | `a b c` | LED `m` |
|--------|:-------:|:-------:|
| Sube `a` | 1 0 0 | apagado: un solo voto |
| Sube `c` | 1 0 1 | **encendido**: dos votos |
| Baja `a` | 0 0 1 | apagado |
| Sube `b` | 0 1 1 | **encendido** |

En el **Esquema sintetizado (Yosys)**, las 5 celdas del paso 9. `Ctrl+C` para terminar.

## Comprueba tu entendimiento

**Una fila, un grupo**
En `mayoria_simple.vhd`, quita el término `(a and b)` y simula con `--assert-level=error`.
→ Falla `a=1 b=1 c=0`: la fila 6, la que solo cubría el grupo `ab`. Vuelve con `git checkout -- mayoria_simple.vhd`.

**La canónica es la tabla**
En `mayoria_canonica.vhd`, cuenta los términos y compáralos con las filas a 1 de la tabla de `mayoria_tb.vhd`.
→ Cuatro términos, uno por cada fila con `m = 1` (011, 101, 110, 111).

**Las celdas no mienten**
Repite el `stat` del paso 9 con la versión simplificada.
→ `Number of cells: 5`, con 3 `$and` y 2 `$or`: los términos de la expresión.

## Investiga

En el paso 9, `opt` dejó la canónica en 13 celdas y la simplificada en 5. Pero en un proyecto real nadie
mira ese esquema: el diseño va a una FPGA, cuya síntesis completa **sí** simplifica y además lo encaja en
[LUTs](../glosario/01-diseno-digital.md#lut). Yosys puede hacer esa síntesis para una FPGA genérica con LUTs de 4 entradas. Con las netlists del
paso 8 ya en `build/`:

```bash
# Síntesis completa para LUTs de 4 entradas, y cuenta de celdas
yosys -q -p "read_verilog build/mayoria_canonica.v; synth -lut 4 -top mayoria_canonica; tee -o /dev/stdout stat" | grep -A1 "Number of cells"
yosys -q -p "read_verilog build/mayoria_simple.v; synth -lut 4 -top mayoria_simple; tee -o /dev/stdout stat" | grep -A1 "Number of cells"
```

```text
   Number of cells:                  1
     $lut                            1
   Number of cells:                  1
     $lut                            1
```

Las dos versiones acaban en **una sola LUT**: una función de 3 entradas cabe entera en una tabla de verdad
de 4 entradas, la escribas como la escribas. Dicho con honestidad: en una FPGA, simplificar a mano no
ahorra nada en este caso; la herramienta lo hace por ti. Lo que sí te da simplificar es **entender** la
función (tres grupos = «dos de tres») y una expresión que se lee y se revisa mejor. Y lo que te da el
testbench exhaustivo es la certeza de que la versión que lees y la que pide la tabla son la misma.
Pregúntale tú a Yosys: ¿cuántas LUT necesita la canónica si la reescribes con 5 entradas?

## Experimenta

Quita el grupo `bc` en lugar del `ac`: `m <= (a and b) or (a and c);`. Antes de simular, mira el mapa del
paso 4 y predice qué fila fallará y a qué instante (cada fila dura 10 ns y se comprueba al final de su tramo).

Reanaliza `mayoria_canonica.vhd`, `mayoria_simple.vhd` y `mayoria_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build mayoria_canonica.vhd mayoria_simple.vhd mayoria_tb.vhd
```

Elabora `mayoria_tb`:

```bash
ghdl -e --std=08 --workdir=build mayoria_tb
```

Simula:

```bash
ghdl -r --std=08 --workdir=build mayoria_tb
```

```text
mayoria_tb.vhd:32:7:@40ns:(assertion error): a=0 b=1 c=1: se esperaba m=1 pero mayoria_simple da m=0
mayoria_tb.vhd:36:7:@40ns:(assertion error): a=0 b=1 c=1: las dos versiones no coinciden (canonica=1, simple=0)
mayoria_tb.vhd:53:5:@90ns:(report note): mayoria: 8 casos OK (canonica = simple = tabla)
simulation finished @90ns
0
```

La fila 3 (`011`), la única que necesita el grupo `bc`, que se comprueba al final de su tramo, a los 40 ns.
Cada grupo del mapa tiene al menos una casilla que solo cubre él: si sobrara, no sería un grupo necesario.
Vuelve con `git checkout -- mayoria_simple.vhd`.

## Constrúyelo tú: tu propio funcion4

**Qué está pasando:** en los pasos has comprobado una simplificación que ya estaba hecha. Ahora la haces
tú, con una función de 4 variables: `f = Σm(0, 2, 5, 7, 8, 10, 13, 15)`, que vale 1 en esas filas de la tabla
(con `a` como bit de más peso: `abcd = 0101` es la fila 5). La [entity](../glosario/02-lenguaje-vhdl.md#entity) `funcion4` tiene dos salidas: en
`f_canonica` escribes la suma de minterms y en `f_simple`, lo que salga de tu mapa de Karnaugh. El
testbench `funcion4_tb.vhd` tiene la tabla de 16 filas como constante y comprueba las dos salidas en todas.

```vhdl
  -- Fila:                                    0123456789012345
  constant TABLA : std_logic_vector(0 to 15) := "1010010110100101";
```

**Cómo se trabaja en cada paso:**

1. Lees para qué es el paso y qué hace el bloque.
2. Copias el bloque y lo pegas en el fichero, **debajo del comentario de ese paso** (`-- --- PASO N …`), en lugar de la línea `-- (pega aquí el bloque del paso N)`.
3. Guardas y vuelves a simular con los mismos comandos. La salida cambia paso a paso: cada vez fallan menos casos.

### 1 — Abrir el esqueleto y simularlo tal cual

**Para qué:** tener la línea base: el testbench recorre las 16 filas y ninguna salida está asignada.

**Qué ocurre:** abres [`construye/M01-03-simplificar-funciones/funcion4.vhd`](../../construye/M01-03-simplificar-funciones/funcion4.vhd):
la entity completa (`a`, `b`, `c`, `d`, `f_canonica`, `f_simple`), la [architecture](../glosario/02-lenguaje-vhdl.md#architecture) vacía y un hueco por
forma. Lo simulas sin tocar nada.

Desde la raíz del repositorio: entra en la carpeta de tu pieza; crea la carpeta de trabajo `build/`.

```bash
cd /workspaces/vhdl-diseno-digital-101/construye/M01-03-simplificar-funciones
mkdir -p build
```

Analiza `funcion4.vhd` y `funcion4_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build funcion4.vhd funcion4_tb.vhd
```

Elabora `funcion4_tb`:

```bash
ghdl -e --std=08 --workdir=build funcion4_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build funcion4_tb --assert-level=error --wave=build/wave.ghw
```

**Resultado esperado:**

```text
funcion4_tb.vhd:28:7:@10ns:(assertion error): fila 0 (abcd=0000): se esperaba f_canonica=1 pero el circuito da f_canonica=U
ghdl:error: assertion failed
ghdl:error: simulation failed
```

**Cómo se lee:** el mensaje dice la fila (`fila 0`), sus bits (`abcd=0000`), qué dice la tabla (`1`) y qué
da el circuito (`U`, sin asignar). El testbench para en la primera comprobación que falla.

### 2 — La forma canónica

**Para qué:** tener una versión que es correcta por construcción, directamente desde la tabla.

**Qué ocurre:** pegas la suma de los ocho minterms (uno por fila a 1) y simulas.

Pega debajo de `-- --- PASO 2`:

```vhdl
  -- Un término AND por cada fila que vale 1 (' = NOT):
  --   fila 0 = 0000 -> a'b'c'd'    fila 8  = 1000 -> ab'c'd'
  --   fila 2 = 0010 -> a'b'cd'     fila 10 = 1010 -> ab'cd'
  --   fila 5 = 0101 -> a'bc'd      fila 13 = 1101 -> abc'd
  --   fila 7 = 0111 -> a'bcd       fila 15 = 1111 -> abcd
  f_canonica <= (not a and not b and not c and not d)   -- fila 0
             or (not a and not b and     c and not d)   -- fila 2
             or (not a and     b and not c and     d)   -- fila 5
             or (not a and     b and     c and     d)   -- fila 7
             or (    a and not b and not c and not d)   -- fila 8
             or (    a and not b and     c and not d)   -- fila 10
             or (    a and     b and not c and     d)   -- fila 13
             or (    a and     b and     c and     d);  -- fila 15
```

**Resultado esperado:**

```text
funcion4_tb.vhd:28:7:@10ns:(assertion error): fila 0 (abcd=0000): se esperaba f_simple=1 pero el circuito da f_simple=U
ghdl:error: assertion failed
ghdl:error: simulation failed
```

**Cómo se lee:** `f_canonica` ya cumple su comprobación en la fila 0 y el fallo pasa a `f_simple`. Como el
testbench comprueba primero la canónica en cada fila y para en el primer fallo, que el mensaje sea de
`f_simple` en la fila 0 significa que la canónica ha pasado esa fila; la comprobación completa de las 16
llega en el paso siguiente, cuando ya no falle nada.

### 3 — La forma simplificada

**Para qué:** encontrar con el mapa de Karnaugh la expresión mínima y comprobar que hace lo mismo.

**Qué ocurre:** dibujas el mapa (filas `ab`, columnas `cd`, las dos en orden Gray), buscas los grupos,
pegas la expresión y simulas.

```text
                cd
            00    01    11    10
          ┌─────┬─────┬─────┬─────┐
  ab = 00 │  1  │  0  │  0  │  1  │    filas 0, 1, 3, 2
          ├─────┼─────┼─────┼─────┤
  ab = 01 │  0  │  1  │  1  │  0  │    filas 4, 5, 7, 6
          ├─────┼─────┼─────┼─────┤
  ab = 11 │  0  │  1  │  1  │  0  │    filas 12, 13, 15, 14
          ├─────┼─────┼─────┼─────┤
  ab = 10 │  1  │  0  │  0  │  1  │    filas 8, 9, 11, 10
          └─────┴─────┴─────┴─────┘
```

Las cuatro **esquinas** son vecinas entre sí (el mapa da la vuelta por arriba y por los lados): un grupo de
cuatro donde `b = 0` y `d = 0`. El **cuadrado central**, otro grupo de cuatro con `b = 1` y `d = 1`.

Pega debajo de `-- --- PASO 3`:

```vhdl
  -- Dos grupos de cuatro unos en el mapa de Karnaugh:
  --   las cuatro esquinas (b=0, d=0)      -> b'd'
  --   el cuadrado central (b=1, d=1)      -> bd
  -- a y c cambian dentro de cada grupo: no aparecen.
  f_simple <= (not b and not d) or (b and d);
```

**Resultado esperado:**

```text
funcion4_tb.vhd:44:5:@170ns:(report note): funcion4: 16 casos OK
simulation finished @170ns
```

**Cómo se lee:** las dos formas cumplen la tabla en las 16 filas (17 tramos de 10 ns contando el `wait` final:
`@170ns`). De ocho términos de cuatro variables a dos de dos: `f = b'd' + bd`. Esa expresión vale 1 cuando
`b` y `d` son iguales: es una XNOR de `b` y `d`, y `a` y `c` no influyen. El mapa te lo ha enseñado sin
hacer álgebra; el testbench, que no te has equivocado.

## Reto

### 1 — Una tercera forma, con una sola puerta

**La situación:** al ver tu `f_simple`, un compañero dice: «eso vale 1 cuando `b` y `d` son iguales; es
una XNOR, escríbelo con un solo operador». Propone `not (b xor d)`. ¿Tiene razón, o se ha comido algún caso?

**Qué haces:** en tu `funcion4.vhd` (con los pasos 2 y 3 hechos), sustituye la línea de `f_simple` por la
propuesta del compañero y simula con los comandos del paso 1. Después, para ver que el testbench no deja
pasar cualquier cosa, prueba un grupo de Karnaugh mal hecho: solo dos de las cuatro esquinas,
`(not a and not b and not d) or (b and d)`.

**Pistas:** `xor` y `not` ya los conoces; los paréntesis van alrededor del `xor` para que el `not` lo niegue
entero. En la tabla, las esquinas del mapa con `a = 1` son las filas 8 y 10.

**Lo que buscas:** «16 casos OK» con la propuesta del compañero, y un fallo en una fila concreta con el
grupo mal hecho.

<details>
<summary>Ver solución</summary>

La propuesta del compañero:

```vhdl
  f_simple <= not (b xor d);
```

```text
funcion4_tb.vhd:44:5:@170ns:(report note): funcion4: 16 casos OK
simulation finished @170ns
```

Tiene razón: `b'd' + bd` es la definición de XNOR, y el testbench exhaustivo lo confirma en las 16 filas.
El grupo mal hecho (solo las esquinas de arriba):

```vhdl
  f_simple <= (not a and not b and not d) or (b and d);
```

```text
funcion4_tb.vhd:28:7:@90ns:(assertion error): fila 8 (abcd=1000): se esperaba f_simple=1 pero el circuito da f_simple=0
ghdl:error: assertion failed
ghdl:error: simulation failed
```

La fila 8 es la primera esquina que el grupo pequeño deja fuera (la 10 también, pero el testbench para en
la primera). En un proyecto real, la forma que se queda es la que mejor se lee para quien revise el
código; las tres generan el mismo comportamiento, y es el testbench quien lo garantiza. Vuelve a dejar
`(not b and not d) or (b and d)` o `not (b xor d)`, la que prefieras: las dos pasan.

**La regla:** dos expresiones son el mismo circuito si coinciden en **todas** las filas de la tabla; con
pocas entradas, un testbench exhaustivo lo demuestra y señala la fila exacta cuando no.

</details>

## Errores frecuentes

| Síntoma | Causa probable | Cómo arreglarlo |
|---------|----------------|-----------------|
| Falla una sola fila de la versión simplificada | Falta un grupo del mapa, o un grupo es más pequeño de lo que debería | Busca en el mapa la casilla de esa fila: el grupo que la cubre es el que falta |
| `only one type of logical operators may be used to combine relation` | Suma de productos escrita sin paréntesis | Un paréntesis por término: `(a and b) or (a and c)` |
| Falla una fila de la canónica | Un minterm con la negación cambiada (`not` en la variable que vale 1) | En cada término, `not` solo en las variables que valen 0 en esa fila |
| Los grupos no salen en el mapa | Columnas en orden binario (00, 01, 10, 11) en lugar de Gray | Orden Gray: 00, 01, 11, 10, en filas y en columnas |
| `se esperaba f_simple=1 pero el circuito da f_simple=U` | El bloque del paso 3 no está pegado, o está en otro hueco | Pega cada bloque debajo de su `-- --- PASO N` |
| `unit "funcion4" not found in library "work"` | Has analizado el testbench antes que el diseño | Analiza en orden (bloque de abajo) |

```bash
# En construye/M01-03-simplificar-funciones: diseño primero, testbench después
ghdl -a --std=08 --workdir=build funcion4.vhd funcion4_tb.vhd
```

## Conclusiones

### Qué es simplificar una función y demostrar que es equivalente

Simplificar es pasar de la forma canónica (un término por cada fila a 1) a una expresión más corta con la
misma tabla de verdad, agrupando unos vecinos en el mapa de Karnaugh. Demostrar que es equivalente es
probar las dos en **todas** las filas:

```text
tabla de verdad ──► forma canónica  (4 términos, 13 celdas) ─┐
       │                                                     ├─► testbench exhaustivo: 8 de 8 filas iguales
       └─► Karnaugh ──► forma simple (3 términos, 5 celdas) ─┘
```

### Cómo debe ser

| Requisito | En el lab |
|-----------|-----------|
| La canónica sale de la tabla, sin pensar | Un término por fila a 1: 4 en la mayoría, 8 en `funcion4` |
| Los grupos del mapa, lo más grandes posible | Grupos de 2 en la mayoría (`ab`, `ac`, `bc`); de 4 en `funcion4` (`b'd'`, `bd`) |
| Todas las filas probadas | 8 de 8 en `mayoria_tb`, 16 de 16 en `funcion4_tb` |
| Comparar contra la tabla y entre versiones | Tres `assert` por fila en `mayoria_tb` |
| Paréntesis en la suma de productos | `(a and b) or (a and c) or (b and c)` |

### Dónde se rompe y cómo lo has detectado

| Fallo | Cómo lo has visto | Qué provoca |
|-------|-------------------|-------------|
| Grupo `ac` olvidado | Falla solo `a=1 b=0 c=1` (fila 5) | Una salida mal en 1 de 8 casos |
| Grupo `bc` olvidado | Falla solo `a=0 b=1 c=1` (fila 3) | Ídem, en otra fila |
| Grupo de 2 en lugar de 4 en `funcion4` | Falla la fila 8 (`abcd=1000`) | La función pierde unos |
| Suma de productos sin paréntesis | Cuatro errores de análisis | No compila |
| Simular sin `--assert-level=error` | Errores y aun así «8 casos OK» y `0` | El fallo pasa como bueno |

### Cómo se perfecciona

Dejando que la herramienta simplifique: en una FPGA, las dos versiones de la mayoría acaban en **una
LUT** (`synth -lut 4`), así que se escribe la forma que mejor se entiende. Simplificar a mano sirve para
entender la función y para revisarla; con más de 4 o 5 variables, la síntesis lo hace mejor. Lo que no se
delega es la prueba: con pocas entradas, exhaustiva; con muchas, contra un [modelo de referencia](../glosario/06-simulacion.md#modelo-de-referencia) (M06).

### En una frase

> 🔑 Simplificar cambia la expresión, no la función: el mapa de Karnaugh propone la versión corta y el
> testbench exhaustivo demuestra que es el mismo circuito, fila a fila.
