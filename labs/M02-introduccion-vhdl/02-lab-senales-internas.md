# Lab — Señales internas y concurrencia

[← Página anterior](01-lab-entity-y-architecture.md) · [Siguiente página →](03-tipos-de-datos.md)

En este lab practicas las **[señales internas](../glosario/02-lenguaje-vhdl.md#senal-interna)** (los cables que unen puertas dentro de un diseño) y la
**[asignación concurrente](../glosario/02-lenguaje-vhdl.md#asignacion-concurrente)** (todas las sentencias funcionan a la vez). El ejercicio es un **sumador
completo**, que suma tres bits, escrito con tres cables internos, en
`ejercicios/M02-02-senales-internas/`. Compruebas que el orden de las líneas no importa, ves los cables
en las ondas y rompes el diseño con dos trampas reales: una coma que cambia el tipo y una señal con dos
sentencias que la escriben. Al final escribes tú un **restador completo**.

### Objetivo

Comprender qué es una señal interna y la asignación concurrente: cómo funcionan, cómo deben ser, cómo
se detectan sus debilidades y cómo se mejoran.

### Punto de partida

- Codespace del curso abierto, con la terminal en `/workspaces/vhdl-diseno-digital-101`.
- Ejercicio: `ejercicios/M02-02-senales-internas/`, con el diseño `sumador_completo.vhd`, su [testbench](../glosario/01-diseno-digital.md#testbench)
  `sumador_completo_tb.vhd` y `placa.yaml`.
- Si has tocado los ficheros en otra ocasión, vuelve al estado de partida:

```bash
# Deshace tus cambios en la carpeta del ejercicio
git checkout -- ejercicios/M02-02-senales-internas
```

### Qué está pasando

Para sumar números de varios bits se suma columna a columna, como a mano: cada columna suma sus dos
bits **y el acarreo que llega de la columna anterior**. Esa pieza es el sumador completo:
`a + b + cin = (cout s)`. Con tres bits a 1, `1 + 1 + 1 = 3 = 11`.

Se construye con cinco puertas. Entre ellas hay cables que no salen del circuito: el resultado de la
primera XOR (`s1`) y los dos acarreos parciales (`c1`, `c2`). En VHDL, un cable es una **señal**:

| En una placa de verdad | En VHDL | En este lab |
|------------------------|---------|-------------|
| Una patilla del chip | Señal declarada en el `port` de la [entity](../glosario/02-lenguaje-vhdl.md#entity) | `a`, `b`, `cin`, `s`, `cout` |
| Una pista de cobre entre dos puertas, dentro | Señal declarada en la [architecture](../glosario/02-lenguaje-vhdl.md#architecture), antes de `begin` | `s1`, `c1`, `c2` |
| Una puerta soldada, siempre conectada | Asignación concurrente `x <= …;` | Las cinco líneas entre `begin` y `end` |

```text
   a ──┬── XOR ── s1 ──┬── XOR ──────────── s
   b ──┘               │
  cin ─────────────────┴── AND ── c2 ──┐
   a, b ── AND ── c1 ──────────────── OR ── cout
```

Las cinco puertas funcionan **a la vez**, siempre. Por eso VHDL describe hardware, no un programa: no
hay «primero esta línea y luego la siguiente».

### 1 — Entrar en la carpeta del ejercicio

```bash
# Entra en la carpeta del ejercicio y mira qué hay
cd ejercicios/M02-02-senales-internas
ls
```

**Resultado esperado:**

```text
placa.yaml  sumador_completo.vhd  sumador_completo_tb.vhd
```

### 2 — Leer el testbench: la especificación

Abre [`sumador_completo_tb.vhd`](../../ejercicios/M02-02-senales-internas/sumador_completo_tb.vhd). Con
tres entradas de un bit hay 8 combinaciones, y el testbench las prueba todas:

```vhdl
    --      a    b    cin  s    cout       a + b + cin = cout s
    probar('0', '0', '0', '0', '0');   --  0 + 0 + 0 = 0  (0) 00
    probar('0', '0', '1', '1', '0');   --  0 + 0 + 1 = 1  (0) 01
    probar('0', '1', '0', '1', '0');   --  0 + 1 + 0 = 1  (0) 01
    probar('0', '1', '1', '0', '1');   --  0 + 1 + 1 = 2  (1) 10
    probar('1', '0', '0', '1', '0');   --  1 + 0 + 0 = 1  (0) 01
    probar('1', '0', '1', '0', '1');   --  1 + 0 + 1 = 2  (1) 10
    probar('1', '1', '0', '0', '1');   --  1 + 1 + 0 = 2  (1) 10
    probar('1', '1', '1', '1', '1');   --  1 + 1 + 1 = 3  (1) 11
```

El testbench solo ve las patillas: `a`, `b`, `cin`, `s`, `cout`. Los cables internos no le importan;
lo que se exige es la tabla.

### 3 — Leer las señales internas

Abre [`sumador_completo.vhd`](../../ejercicios/M02-02-senales-internas/sumador_completo.vhd) y mira la
architecture:

```vhdl
architecture rtl of sumador_completo is
  -- zona de declaraciones: los cables internos (no son patillas)
  signal s1 : std_logic;        -- a XOR b
  signal c1 : std_logic;        -- acarreo de a + b
  signal c2 : std_logic;        -- acarreo de s1 + cin
begin
  -- cinco sentencias concurrentes = cinco puertas funcionando a la vez
  s1   <= a xor b;
  s    <= s1 xor cin;
  c1   <= a and b;
  c2   <= s1 and cin;
  cout <= c1 or c2;
end architecture rtl;
```

| Parte | Qué dice |
|-------|----------|
| `signal s1 : std_logic;` | Un cable de 1 bit llamado `s1`. Se declara **entre `is` y `begin`**, no tiene modo (`in`/`out`): no es una patilla |
| `s1 <= a xor b;` | La salida de una XOR conectada al cable `s1` |
| `s <= s1 xor cin;` | Otra XOR que **lee** el cable `s1`: así se unen las dos puertas |
| Cada señal aparece **una vez** a la izquierda de `<=` | Cada cable tiene una sola puerta que lo escribe |

### 4 — Analizar, elaborar y simular

```bash
mkdir -p build
```

Analiza el diseño y después el testbench:

```bash
ghdl -a --std=08 --workdir=build sumador_completo.vhd sumador_completo_tb.vhd
```

Elabora el testbench:

```bash
ghdl -e --std=08 --workdir=build sumador_completo_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build sumador_completo_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

[`ghdl -a`](../comandos-lab.md#ghdl-a) · [`ghdl -e`](../comandos-lab.md#ghdl-e) · [`ghdl -r`](../comandos-lab.md#ghdl-r)

**Resultado esperado:**

```text
sumador_completo_tb.vhd:44:5:@90ns:(report note): sumador_completo: 8 casos OK
simulation finished @90ns
0
```

Ocho casos de 10 ns más el `wait for T` final: 90 ns.

### 5 — Ver las patillas y los cables en Surfer

En las ondas también están los cables internos, aunque el testbench no los vea. Están dentro de `dut`.

```bash
# Abre las ondas
code build/wave.ghw
```

1. En **Scopes**, haz clic en `sumador_completo_tb` y añade desde **Variables** `a`, `b`, `cin`, `s` y
   `cout` ([añadir señales](../surfer.md#anadir-senales)).
2. En **Scopes**, despliega `sumador_completo_tb` y haz clic en `dut`. En **Variables** aparecen también
   `s1`, `c1` y `c2`: añádelos.
3. Pon el cursor en el tramo de 70 ns a 80 ns (el caso `1 + 1 + 1`) ([cursor](../surfer.md#cursores)).

**Resultado esperado:** en ese tramo, `a=1`, `b=1`, `cin=1`; dentro, `s1=0` (porque `a xor b` es 0),
`c1=1` y `c2=0`; fuera, `s=1` y `cout=1`. En el tramo de 30 ns a 40 ns (`0 + 1 + 1`) es al revés:
`s1=1`, `c1=0`, `c2=1`.

> [!WARNING]
> Añade **todas** las entradas, también `cin`. Sin `cin` en la vista, el caso `0 + 1 + 1` parece
> `0 + 1 = 2` y da la impresión de que el sumador falla.

### 6 — Experimento: cambiar el orden de las líneas

En un programa, cambiar el orden de las instrucciones cambia el resultado. Aquí no. Pon las cinco
sentencias **al revés**, de la última a la primera, de modo que `s1` se use antes de la línea que lo
escribe:

```vhdl
  cout <= c1 or c2;
  c2   <= s1 and cin;
  c1   <= a and b;
  s    <= s1 xor cin;
  s1   <= a xor b;
```

Guarda y vuelve a [analizar, elaborar](../glosario/01-diseno-digital.md#flujo-ghdl) y simular.

Los mismos tres comandos de siempre:

```bash
ghdl -a --std=08 --workdir=build sumador_completo.vhd sumador_completo_tb.vhd
```

Elabora `sumador_completo_tb`:

```bash
ghdl -e --std=08 --workdir=build sumador_completo_tb
```

Simula:

```bash
ghdl -r --std=08 --workdir=build sumador_completo_tb --assert-level=error
echo $?
```

**Resultado esperado:**

```text
sumador_completo_tb.vhd:44:5:@90ns:(report note): sumador_completo: 8 casos OK
simulation finished @90ns
0
```

Exactamente lo mismo. Cada línea describe una puerta soldada en la placa: da igual en qué orden las
dibujes en el esquema, el circuito es el mismo. Cuando cambia una entrada, el simulador recalcula
todas las sentencias que la leen, y después las que leen a esas, hasta que nada cambia. Deja las líneas
como prefieras; el orden original se lee mejor.

> [!NOTE]
> Una **señal** es un cable: tiene un valor en cada instante y se ve en las ondas. Más adelante, dentro
> de un `process`, aparecerán las **variables** (`variable x : …; x := …;`), que se asignan con `:=` y
> son otra cosa: valores de trabajo del simulador, sin cable propio y sin ondas en [Surfer](../glosario/01-diseno-digital.md#surfer).

### 7 — Romper: la coma que cambia el tipo

Al pasar a un sumador de 3 bits, un asistente de código sugirió una línea así para las entradas, y
el `cin` salió de 3 bits. Compruébalo en este diseño: sustituye las dos líneas

```vhdl
    a, b : in  std_logic;       -- bits a sumar
    cin  : in  std_logic;       -- acarreo que llega de la columna anterior
```

por esta sola:

```vhdl
    a, b, cin : in std_logic_vector(2 downto 0);   -- ¿3 bits?
```

Guarda y analiza solo el diseño.

```bash
# Analiza el diseño con la lista de puertos cambiada
ghdl -a --std=08 --workdir=build sumador_completo.vhd
echo $?
```

**Resultado esperado:**

```text
sumador_completo.vhd:26:13:error: no function declarations for operator "xor"
  s1   <= a xor b;
            ^
sumador_completo.vhd:27:14:error: no function declarations for operator "xor"
  s    <= s1 xor cin;
             ^
sumador_completo.vhd:28:13:error: no function declarations for operator "and"
  c1   <= a and b;
            ^
sumador_completo.vhd:29:14:error: no function declarations for operator "and"
  c2   <= s1 and cin;
             ^
1
```

En una lista con comas, **todos los nombres comparten el modo y el tipo** de detrás de los dos puntos:
`a`, `b` **y** `cin` son ahora vectores de 3 bits. [GHDL](../glosario/01-diseno-digital.md#ghdl) no dice «`cin` es un vector»: dice que no hay
una `xor` que combine esos tipos y dé un `std_logic` (`s1` sigue siendo de 1 bit). Fíjate en la línea
27: `s1 xor cin` mezcla un bit con un vector. En un sumador de 3 bits de verdad, la forma correcta es
`a, b : in std_logic_vector(2 downto 0);` y `cin` en **su propia línea**, `cin : in std_logic;`.

Pasa el ratón sobre `cin` en el editor: VHDL LS te dice su tipo. Vuelve al estado de partida:

```bash
# Recupera el diseño original
git checkout -- sumador_completo.vhd
```

### 8 — Romper: dos sentencias escriben la misma señal

Cada cable tiene una sola puerta que lo escribe. Añade, debajo de `cout <= c1 or c2;`, una segunda
sentencia que escriba `cout`:

```vhdl
  cout <= a and b;
```

Guarda y simula **sin** `--assert-level=error`, para ver todos los casos que fallan y no solo el primero.

Reanaliza `sumador_completo.vhd` y `sumador_completo_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build sumador_completo.vhd sumador_completo_tb.vhd
```

Elabora `sumador_completo_tb`:

```bash
ghdl -e --std=08 --workdir=build sumador_completo_tb
```

Simula:

```bash
ghdl -r --std=08 --workdir=build sumador_completo_tb
echo $?
```

**Resultado esperado:**

```text
sumador_completo_tb.vhd:26:7:@40ns:(assertion error): a=0 b=1 cin=1: se esperaba cout=1 s=0, pero el circuito da cout=X s=0
sumador_completo_tb.vhd:26:7:@60ns:(assertion error): a=1 b=0 cin=1: se esperaba cout=1 s=0, pero el circuito da cout=X s=0
sumador_completo_tb.vhd:44:5:@90ns:(report note): sumador_completo: 8 casos OK
simulation finished @90ns
0
```

GHDL analiza y elabora sin quejarse: `std_logic` es un tipo **[resuelto](../glosario/02-lenguaje-vhdl.md#tipo-resuelto)**, que admite varios escritores
y calcula el resultado. Cuando los dos dicen lo mismo, sale ese valor; cuando uno dice `'1'` (`c1 or
c2`) y el otro `'0'` (`a and b`), sale `'X'`, **conflicto**: en un circuito real serían dos salidas
cortocircuitadas. Solo pasa en `0 + 1 + 1` y `1 + 0 + 1`, por eso los demás casos no lo delatan.

Fíjate también en el final: `8 casos OK` y código `0` **aunque han fallado dos casos**. Sin
`--assert-level=error`, GHDL avisa y sigue. Por eso el curso la pone siempre.

### 9 — Verlo en la placa virtual

Vuelve al diseño correcto y míralo en la placa.

Recupera el diseño original y vuelve a la raíz:

```bash
git checkout -- sumador_completo.vhd
cd /workspaces/vhdl-diseno-digital-101
```

Monta el sumador completo en la placa virtual:

```bash
scripts/placa.sh ejercicios/M02-02-senales-internas
```

[Ficha de `scripts/placa.sh`](../comandos-lab.md#placa-sh)

**Resultado esperado** (última línea):

```text
     0.00ns INFO     cocotb.sumador_completo            Placa virtual de 'sumador_completo' en http://localhost:8080  (Ctrl+C para parar)
```

En **ENTRADAS** hay tres interruptores, `a`, `b` y `cin`. Sube `a` y `b`: se enciende `cout` y `s`
queda apagado (`1 + 1 = 10`). Sube también `cin`: se encienden los dos (`1 + 1 + 1 = 11`). Baja `a`:
`cout` sigue encendido y `s` se apaga (`0 + 1 + 1 = 10`). En el **Osciloscopio**, la traza `cout&s` va
de 2 a 3 y a 2. En **Esquema sintetizado ([Yosys](../glosario/01-diseno-digital.md#yosys))** hay cinco celdas: dos `$xor`, dos `$and` y un `$or`,
una por sentencia. La placa no enseña `s1`, `c1` ni `c2`: son cables internos. `Ctrl+C` para parar.

## Comprueba tu entendimiento

**Patilla o cable**
Mira `sumador_completo.vhd` y di cuáles de `a`, `s1`, `cout`, `c2` son patillas y cuáles cables internos.
→ `a` y `cout` están en el `port`: son patillas. `s1` y `c2` se declaran con `signal` en la architecture: son internos.

**El orden**
Mueve `s1 <= a xor b;` al final de las cinco sentencias, analiza, elabora y simula.
→ `8 casos OK`: el orden de las sentencias concurrentes no cambia el circuito.

**Dónde está `s1` en las ondas**
En Surfer, busca `s1` en el scope del testbench y luego en `dut`.
→ Solo está en `dut`: es un cable del sumador, no del testbench.

## Investiga

¿Existen de verdad los cables internos en el circuito? Pídele a GHDL el circuito que describe tu VHDL.

```bash
# Desde la carpeta del ejercicio, con el diseño analizado
ghdl --synth --std=08 --workdir=build --out=verilog sumador_completo
```

[Ficha de `ghdl --synth`](../comandos-lab.md#ghdl-synth)

**Resultado esperado:**

```text
module sumador_completo
  (input  a,
   input  b,
   input  cin,
   output s,
   output cout);
  wire s1;
  wire c1;
  wire c2;
  wire n2_o;
  wire n3_o;
  wire n4_o;
  wire n5_o;
  wire n6_o;
  assign s = n3_o;
  assign cout = n6_o;
  /* sumador_completo.vhd:22:10  */
  assign s1 = n2_o; // (signal)
  /* sumador_completo.vhd:23:10  */
  assign c1 = n4_o; // (signal)
  /* sumador_completo.vhd:24:10  */
  assign c2 = n5_o; // (signal)
  /* sumador_completo.vhd:27:13  */
  assign n2_o = a ^ b;
  /* sumador_completo.vhd:28:14  */
  assign n3_o = s1 ^ cin;
  /* sumador_completo.vhd:29:13  */
  assign n4_o = a & b;
  /* sumador_completo.vhd:30:14  */
  assign n5_o = s1 & cin;
  /* sumador_completo.vhd:31:14  */
  assign n6_o = c1 | c2;
endmodule
```

Las patillas son `input` y `output`; `s1`, `c1` y `c2` son `wire`, cables. Cada `assign` con `^`, `&` o
`|` es una puerta, con el comentario de la línea del VHDL de la que sale (líneas 27 a 31). Busca qué
puerta escribe `cout` y de qué cables lee.

## Experimenta

En el paso 8 la doble asignación simulaba (con `'X'`). **Predice** qué pasará si en lugar de simular le
pides a GHDL que la sintetice: ¿te dará un circuito con dos puertas unidas, o se negará? Vuelve a añadir
`cout <= a and b;` debajo de `cout <= c1 or c2;` y prueba.

Analiza `sumador_completo.vhd`:

```bash
ghdl -a --std=08 --workdir=build sumador_completo.vhd
```

Sintetiza `sumador_completo` a Verilog:

```bash
ghdl --synth --std=08 --workdir=build --out=verilog sumador_completo > /dev/null
echo $?
```

**Resultado esperado:**

```text
sumador_completo.vhd:16:5:error: multiple assignments for "cout" offsets 0:0
    cout : out std_logic        -- acarreo que sale hacia la columna siguiente
    ^
1
```

La [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) se niega: no hay forma de construir en una FPGA dos puertas que empujan el mismo cable. La
simulación lo dejaba pasar con un `'X'` en dos casos; la síntesis lo para siempre.

## Mejora

Quita la segunda asignación a `cout` (o recupera el fichero) y comprueba que el diseño vuelve a
simular y a sintetizarse.

Recupera el diseño correcto:

```bash
git checkout -- sumador_completo.vhd
```

Analiza `sumador_completo.vhd` y `sumador_completo_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build sumador_completo.vhd sumador_completo_tb.vhd
```

Elabora `sumador_completo_tb`:

```bash
ghdl -e --std=08 --workdir=build sumador_completo_tb
```

Simula:

```bash
ghdl -r --std=08 --workdir=build sumador_completo_tb --assert-level=error
```

Sintetiza `sumador_completo` a Verilog:

```bash
ghdl --synth --std=08 --workdir=build --out=verilog sumador_completo > build/sumador_completo.v
echo $?
```

**Resultado esperado:**

```text
sumador_completo_tb.vhd:44:5:@90ns:(report note): sumador_completo: 8 casos OK
simulation finished @90ns
0
```

La regla que sale de aquí: **una señal, un solo sitio que la escribe**. Si dos condiciones deciden el
valor de `cout`, se combinan en una sola expresión (`cout <= c1 or c2;`), no en dos sentencias.

## Constrúyelo tú: tu propio restador completo

**Qué está pasando:** el sumador completo venía escrito. Ahora escribes tú un **restador completo**:
resta dos bits y el préstamo que pide la columna anterior, `a - b - bin`, y da la diferencia `d` y el
préstamo `bout` que se pide a la columna siguiente. Se construye como el sumador: dos semirrestadores
unidos por cables internos. Tú declaras esos cables y escribes las puertas.

**Cómo se trabaja en cada paso:**

1. Lees para qué es el paso y qué hace el bloque.
2. Copias el bloque y lo pegas en el fichero, **debajo del comentario de ese paso** (`-- --- PASO N …`), en lugar de la línea `-- (pega aquí el bloque del paso N)`.
3. Guardas y vuelves a simular con los mismos comandos. La salida cambia paso a paso: cada vez fallan menos casos.

```text
   a ──┬── XOR ── d1 ──┬── XOR ────────────────── d
   b ──┘               │
  bin ─────────────────┴── AND (not d1) ── p2 ──┐
   a, b ── AND (not a) ── p1 ─────────────────── OR ── bout
```

### 1 — Abrir el esqueleto y simularlo tal cual

**Para qué:** ver la especificación y el punto de partida antes de escribir nada.

**Qué ocurre:** abres el testbench
[`construye/M02-02-senales-internas/restador_completo_tb.vhd`](../../construye/M02-02-senales-internas/restador_completo_tb.vhd)
(los 8 casos de la resta) y el esqueleto
[`construye/M02-02-senales-internas/restador_completo.vhd`](../../construye/M02-02-senales-internas/restador_completo.vhd):
la entity completa y la architecture con un hueco en la zona de declaraciones (antes de `begin`) y dos
huecos para las sentencias. Lo simulas sin tocar nada.

Entra en la carpeta de tu restador completo:

```bash
cd /workspaces/vhdl-diseno-digital-101/construye/M02-02-senales-internas
mkdir -p build
```

Analiza `restador_completo.vhd` y `restador_completo_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build restador_completo.vhd restador_completo_tb.vhd
```

Elabora `restador_completo_tb`:

```bash
ghdl -e --std=08 --workdir=build restador_completo_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build restador_completo_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
restador_completo_tb.vhd:26:7:@10ns:(assertion error): a=0 b=0 bin=0: se esperaba bout=0 d=0, pero el circuito da bout=U d=U
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** analiza y elabora, pero `d` y `bout` no tienen quien las escriba: `'U'` desde el
primer caso.

### 2 — Los cables internos

**Para qué:** tener con nombre los tres cables que unen las puertas.

**Qué ocurre:** declaras tres señales de 1 bit en la zona de declaraciones de la architecture, entre
`architecture … is` y `begin`.

Pega debajo de `-- --- PASO 2`:

```vhdl
  signal d1 : std_logic;        -- a - b       (diferencia del primer semirrestador)
  signal p1 : std_logic;        -- préstamo de a - b
  signal p2 : std_logic;        -- préstamo de d1 - bin
```

**Resultado esperado:**

```text
restador_completo_tb.vhd:26:7:@10ns:(assertion error): a=0 b=0 bin=0: se esperaba bout=0 d=0, pero el circuito da bout=U d=U
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** nada cambia. Declarar un cable no lo conecta a nada: existe, vale `'U'` y nadie lo
escribe ni lo lee todavía. Si lo pegas después de `begin`, GHDL da un error de sintaxis: las
declaraciones van antes.

### 3 — La diferencia `d`

**Para qué:** que la diferencia salga bien en los 8 casos.

**Qué ocurre:** escribes las dos XOR: la primera resta `a - b` y deja el resultado en `d1`; la segunda
le resta `bin`.

Pega debajo de `-- --- PASO 3`:

```vhdl
  d1 <= a xor b;                -- primer semirrestador: a - b
  d  <= d1 xor bin;             -- segundo semirrestador: d1 - bin
```

**Resultado esperado:**

```text
restador_completo_tb.vhd:26:7:@10ns:(assertion error): a=0 b=0 bin=0: se esperaba bout=0 d=0, pero el circuito da bout=U d=0
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** `d` ya es correcta (en el primer caso, `d=0`, como se esperaba); el fallo es solo
`bout=U`. La segunda XOR lee el cable `d1` que escribe la primera: así se unen dos puertas.

### 4 — El préstamo `bout`

**Para qué:** completar el restador.

**Qué ocurre:** escribes los dos préstamos parciales (uno por semirrestador) y los juntas con una OR:
se pide prestado si lo pide cualquiera de las dos restas.

Pega debajo de `-- --- PASO 4`:

```vhdl
  p1   <= (not a) and b;        -- 0 - 1 en la primera resta
  p2   <= (not d1) and bin;     -- 0 - 1 en la segunda resta
  bout <= p1 or p2;             -- se pide prestado si lo pide alguna de las dos
```

**Resultado esperado:**

```text
restador_completo_tb.vhd:44:5:@90ns:(report note): restador_completo: 8 casos OK
simulation finished @90ns
0
```

**Cómo se lee:** los 8 casos pasan. Has escrito ocho sentencias en total (tres declaraciones y cinco
puertas), igual que el sumador. Compara: donde el sumador usa `a and b`, el restador usa `(not a) and b`.

### 5 — Verlo en las ondas y en la placa

**Para qué:** ver tus cables internos y jugar con el diseño.

**Qué ocurre:** abres las ondas, añades `a`, `b`, `bin`, `d`, `bout` y, desde `dut`, `d1`, `p1` y `p2`
([añadir señales](../surfer.md#anadir-senales)). Después arrancas la placa desde la raíz.

Las ondas de tu restador:

```bash
code build/wave.ghw
```

Desde la raíz: tu restador en la placa virtual.

```bash
cd /workspaces/vhdl-diseno-digital-101
scripts/placa.sh construye/M02-02-senales-internas
```

**Resultado esperado** (última línea de la placa):

```text
     0.00ns INFO     cocotb.restador_completo           Placa virtual de 'restador_completo' en http://localhost:8080  (Ctrl+C para parar)
```

**Cómo se lee:** en las ondas, en el tramo de 30 ns a 40 ns (`0 - 1 - 1`), `d1=1`, `p1=1`, `p2=0`,
`d=0` y `bout=1`: el resultado `10` es -2. En la placa, con solo `bin` arriba (`0 - 0 - 1`) se encienden
`bout` y `d` (`11`, -1). `Ctrl+C` para parar.

## Reto

### 1 — Sin cables internos

**La situación:** un compañero dice que las señales internas sobran: el sumador completo se puede
escribir con dos líneas, `s <= a xor b xor cin;` y `cout <= (a and b) or ((a xor b) and cin);`, y
«así el circuito es más pequeño».

**Qué haces:** en `ejercicios/M02-02-senales-internas/sumador_completo.vhd`, sustituyes la architecture
entera por una sin `signal`, con esas dos líneas. Pasas el testbench, sintetizas con `ghdl --synth` y
cuentas las celdas con Yosys. Comparas con el diseño original.

**Pistas:** `ghdl --synth … --out=verilog sumador_completo > build/sumador_completo.v` deja el circuito
en un fichero; Yosys lo optimiza y cuenta las celdas con
`yosys -q -p 'read_verilog build/sumador_completo.v; proc; opt; clean -purge; tee -o /dev/stdout stat' | grep -A4 'Number of cells'`.
Haz lo mismo con el original (`git checkout -- sumador_completo.vhd`).

**Lo que buscas:** saber si el circuito es más pequeño, con números.

<details>
<summary>Ver solución</summary>

```vhdl
architecture rtl of sumador_completo is
begin
  -- sin cables internos: cada salida en una sola expresión
  s    <= a xor b xor cin;
  cout <= (a and b) or ((a xor b) and cin);
end architecture rtl;
```

Simula, sintetiza y cuenta celdas:

```bash
ghdl -a --std=08 --workdir=build sumador_completo.vhd sumador_completo_tb.vhd
```

Elabora `sumador_completo_tb`:

```bash
ghdl -e --std=08 --workdir=build sumador_completo_tb
```

Simula:

```bash
ghdl -r --std=08 --workdir=build sumador_completo_tb --assert-level=error
```

Sintetiza `sumador_completo` a Verilog:

```bash
ghdl --synth --std=08 --workdir=build --out=verilog sumador_completo > build/sumador_completo.v
yosys -q -p 'read_verilog build/sumador_completo.v; proc; opt; clean -purge; tee -o /dev/stdout stat' | grep -A4 'Number of cells'
```

```text
sumador_completo_tb.vhd:44:5:@90ns:(report note): sumador_completo: 8 casos OK
simulation finished @90ns
   Number of cells:                  5
     $and                            2
     $or                             1
     $xor                            2
```

Con el diseño original sale **lo mismo**: 5 celdas, dos `$xor`, dos `$and` y un `$or`. En el Verilog de
`ghdl --synth` de la versión sin cables, `a ^ b` aparece **dos veces** (una por línea); Yosys ve que es
la misma puerta y la comparte. El circuito no es más pequeño ni más grande: es el mismo. Lo que cambia
es la lectura: con `s1` se ve que la XOR se reutiliza, y en las ondas puedes mirar ese cable.
**La regla:** una señal interna da nombre a un cable; no añade hardware. Úsala cuando un resultado
intermedio se usa más de una vez o cuando quieres verlo en las ondas.

</details>

## Errores frecuentes

| Síntoma | Causa probable | Cómo arreglarlo |
|---------|----------------|-----------------|
| `no function declarations for operator "xor"` | Mezclas un `std_logic` con un vector; a menudo por una lista con comas (`a, b, cin : … vector`) | Declara cada patilla con su tipo; `cin` en su propia línea |
| Un caso da `X` en el mensaje del `assert` | Dos sentencias escriben la misma señal | Una señal, una sola sentencia que la escribe |
| `multiple assignments for "x"` al sintetizar | Lo mismo: doble escritura | Junta las dos condiciones en una expresión |
| Fallan casos, pero sale `N casos OK` y código 0 | Simulas sin `--assert-level=error` | Añade siempre `--assert-level=error` |
| `signal` después de `begin` da error de sintaxis | Las declaraciones van entre `is` y `begin` | Mueve la declaración arriba |
| Un cable interno vale `U` en las ondas | Se declaró, pero ninguna sentencia lo escribe | Añade su asignación `x <= …;` |
| En Surfer no aparece `s1` | Lo buscas en el testbench, no en `dut` | Despliega el testbench y haz clic en `dut` |

```bash
# Si te pierdes, vuelve al estado de partida del ejercicio
git checkout -- ejercicios/M02-02-senales-internas
```

## Conclusiones

### Qué es una señal interna

Un cable con nombre dentro de una architecture: se declara entre `is` y `begin` con `signal`, lo escribe
una sentencia y lo leen las que lo necesitan. Las patillas son señales del `port`; los cables internos,
señales de la architecture. Todas las sentencias concurrentes funcionan a la vez: el orden de las
líneas no importa.

```mermaid
flowchart LR
  a & b --> X1[XOR] --> s1((s1))
  s1 & cin --> X2[XOR] --> s
  a & b --> A1[AND] --> c1((c1))
  s1 & cin --> A2[AND] --> c2((c2))
  c1 & c2 --> O1[OR] --> cout
```

### Cómo debe ser

| Requisito | En el lab |
|-----------|-----------|
| Los cables internos se declaran antes de `begin` | `signal s1, c1, c2` en la zona de declaraciones |
| Cada señal tiene un solo escritor | `cout <= c1 or c2;` y nada más |
| Cada patilla con su tipo, sin listas con comas que mezclen anchos | `a, b : in std_logic;` y `cin : in std_logic;` |
| Se simula con `--assert-level=error` | Sin ella, dos fallos y código 0 |
| Todas las entradas en las ondas | `cin` añadido en Surfer |

### Dónde se rompe y cómo lo has detectado

| Fallo | Cómo lo has visto | Qué provoca |
|-------|-------------------|-------------|
| `a, b, cin : in std_logic_vector(2 downto 0)` | `ghdl -a`: `no function declarations for operator "xor"` | `cin` pasa a ser de 3 bits; no analiza |
| Dos sentencias escriben `cout` | `cout=X` en `0 + 1 + 1` y `1 + 0 + 1` | Conflicto en simulación; la síntesis lo rechaza (`multiple assignments`) |
| Simular sin `--assert-level=error` | `8 casos OK` y `0` con dos fallos | Una prueba que miente |
| Reordenar las líneas | `8 casos OK` | Nada: es el mismo circuito |

### Cómo se perfecciona

En proyectos reales, los cables internos llevan nombres que dicen qué transportan (`acarreo_parcial`,
no `x2`), cada patilla se declara en su línea, y la síntesis se pasa a menudo: detecta dobles
escrituras que la simulación disimula con un `'X'` en unos pocos casos. Las piezas que se repiten
(dos semisumadores dentro de un sumador completo) se escriben una vez y se colocan como [instancias](../glosario/07-buenas-practicas.md#instancia), con
`entity work.X` y `port map`.

### En una frase

> 🔑 Una señal es un cable con un solo escritor, y todas las sentencias de una architecture funcionan a la vez, en cualquier orden.
