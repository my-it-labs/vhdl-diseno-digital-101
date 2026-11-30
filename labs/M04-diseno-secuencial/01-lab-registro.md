# Lab — Flip-flops y registros

[← Página anterior](00-reloj-y-flip-flops.md) · [Siguiente página →](02-lab-contador.md)

En este lab practicas el **[flip-flop D](../glosario/04-secuencial.md#flip-flop-d)** y el **[registro](../glosario/04-secuencial.md#registro)** con un registro de 4 bits con [reset síncrono](../glosario/04-secuencial.md#reset-sincrono)
y [enable](../glosario/04-secuencial.md#enable) (`registro4`), en `ejercicios/M04-01-registro/`. Lo simulas, lo miras en las ondas, lo
rompes con tres trampas reales de los procesos con [reloj](../glosario/04-secuencial.md#reloj) y lo pruebas en la [placa virtual](../glosario/01-diseno-digital.md#placa-virtual). Después
escribes tú un [registro de desplazamiento](../glosario/04-secuencial.md#registro-de-desplazamiento).

### Objetivo

Comprender qué es un flip-flop D y un registro descrito con `rising_edge`: cómo funciona, cómo debe
ser, cómo se detectan sus debilidades y cómo se mejora.

### Punto de partida

- Codespace del curso abierto, con la terminal en `/workspaces/vhdl-diseno-digital-101`.
- Ejercicio: `ejercicios/M04-01-registro/`, con el diseño `registro4.vhd`, su [testbench](../glosario/01-diseno-digital.md#testbench)
  `registro4_tb.vhd` y `placa.yaml`.
- Si has tocado ficheros de la carpeta en otro momento, vuelve al estado de partida:

Deja la carpeta del ejercicio como en el repositorio:

```bash
git checkout -- ejercicios/M04-01-registro
```

Entra en la carpeta del ejercicio:

```bash
cd ejercicios/M04-01-registro
```

### Qué está pasando

Un registro es la pieza de memoria de cualquier circuito digital: el dato que llega por un bus y hay
que retener hasta que se use, la configuración que un procesador escribe en un periférico, el valor
de un [contador](../glosario/04-secuencial.md#contador) o el estado de una [máquina de estados](../glosario/05-maquinas-de-estados.md#maquina-de-estados). Por dentro son **N flip-flops D** con el mismo
reloj: en cada [flanco de subida](../glosario/04-secuencial.md#flanco-de-subida), cada uno copia su bit de entrada o se queda como estaba.

| En un circuito real | En este lab |
|---------------------|-------------|
| El oscilador de la placa (cristal de 50 MHz, por ejemplo) | `clk`: en el testbench, 10 ns de periodo; en la placa virtual, la propia placa |
| El botón de reset o la señal de arranque | `rst`, reset síncrono: solo se mira en el flanco |
| «Escribe ahora» (la señal de escritura de un bus) | `en`: con 1, el registro carga `d`; con 0, mantiene |
| El dato | `d`, 4 bits |
| Lo guardado | `q`, 4 bits: 4 flip-flops |

### 1 — Leer el testbench: la especificación

Antes del diseño, lee qué se le exige. Abre
[`registro4_tb.vhd`](../../ejercicios/M04-01-registro/registro4_tb.vhd): el testbench es la
especificación. Cada caso pone las entradas justo después de un flanco de subida y comprueba **dos
cosas**: que en el flanco de **bajada** `q` todavía no ha cambiado y que, tras el flanco de **subida**,
`q` vale lo esperado.

```vhdl
--      rst  en   d       q esperado
probar('1', '0', "1111", "0000");         -- 1 reset: q a 0 aunque d = 1111
probar('0', '1', "1010", "1010");         -- 2 carga 1010
probar('0', '0', "0101", "1010");         -- 3 en = 0: mantiene 1010 aunque d cambie
probar('0', '0', "1111", "1010");         -- 4 sigue manteniendo
probar('0', '1', "0101", "0101");         -- 5 carga 0101
probar('1', '1', "1111", "0000");         -- 6 reset y carga a la vez: gana el reset
probar('0', '1', "1001", "1001");         -- 7 carga 1001
```

Fíjate también en el reloj y en cómo termina:

```vhdl
signal clk : std_logic := '0';              -- ¡con valor inicial! (not 'U' = 'U')
...
clk <= not clk after T / 2 when not fin;    -- cambia cada 5 ns mientras fin = false
...
report "registro4: 7 casos OK";
fin <= true;                                -- para el reloj
wait;                                       -- sin eventos pendientes: la simulación termina
```

El reloj se para con `fin`: si no se parase, la simulación no acabaría nunca, porque siempre habría
un cambio de `clk` pendiente.

### 2 — Leer el diseño

Abre [`registro4.vhd`](../../ejercicios/M04-01-registro/registro4.vhd). Todo el registro es un
proceso:

```vhdl
registro: process (clk)                  -- clk lo DESPIERTA (al subir y al bajar)
begin
  if rising_edge(clk) then               -- rising_edge FILTRA: solo el flanco de subida
    if rst = '1' then
      q <= (others => '0');              -- reset síncrono: se mira solo en el flanco
    elsif en = '1' then
      q <= d;                            -- carga
    end if;                              -- si en = '0', q conserva su valor: memoria
  end if;
end process registro;
```

No hay ninguna línea que diga «mantén `q`»: si en un flanco no se asigna `q`, conserva lo que tenía.
Eso, en hardware, es un flip-flop.

### 3 — Simular

Analizas los dos ficheros (primero el diseño, después el testbench), elaboras el testbench y lo
ejecutas.

GHDL no crea la carpeta de trabajo:

```bash
mkdir -p build
```

Analiza de abajo arriba: el diseño y después el testbench.

```bash
ghdl -a --std=08 --workdir=build registro4.vhd registro4_tb.vhd
```

Elabora el testbench:

```bash
ghdl -e --std=08 --workdir=build registro4_tb
```

Simula, para si un assert falla y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build registro4_tb --assert-level=error --wave=build/wave.ghw
echo $?   # 0 = todo bien
```

Fichas: [`ghdl -a`](../comandos-lab.md#ghdl-a) · [`ghdl -e`](../comandos-lab.md#ghdl-e) · [`ghdl -r`](../comandos-lab.md#ghdl-r).

**Resultado esperado:**

```text
registro4_tb.vhd:70:5:@86ns:(report note): registro4: 7 casos OK
0
```

Los 7 casos pasan y la simulación acaba en 86 ns: 1 ns del arranque, 7 ciclos de 10 ns, 5 ns hasta el
primer flanco y el `wait for T` final. Como el testbench termina con `wait` (y no con `std.env.finish`),
no aparece la línea `simulation finished`: la simulación acaba porque ya no queda nada pendiente.

### 4 — Ver en las ondas que `q` solo cambia en el flanco

Abre `build/wave.ghw` con [Surfer](../glosario/01-diseno-digital.md#surfer) ([cómo abrirlo](../surfer.md#abrir)). En **Scopes**, haz clic en
`registro4_tb` y añade desde **Variables** ([añadir señales](../surfer.md#anadir-senales)) `clk`, `rst`,
`en`, `d` y `q`. Pon `d` y `q` en **Binary** ([formato de bus](../surfer.md#formato-bus)).

**Resultado esperado:** `d`, `rst` y `en` cambian 1 ns después de cada flanco de subida (en 6, 16,
26… ns); `q` cambia **justo en** los flancos de subida (en 15 ns pasa a `0000`, en 25 ns a `1010`…)
y nunca en los de bajada. Pon el cursor ([cursores](../surfer.md#cursores)) en 31 ns: `d` vale `0101`
y `en` vale 0, y `q` sigue en `1010` hasta el final del caso 4.

Antes del primer flanco con reset, `q` vale `UUUU`: un flip-flop no tiene valor hasta que alguien se
lo da. Por eso existe el reset.

### 5 — Romper: el reloj sin valor inicial

Es una trampa real: declarar el reloj del testbench sin `:= '0'`. Cambia en `registro4_tb.vhd` la
línea del reloj:

```vhdl
  signal clk : std_logic;                     -- SIN valor inicial
```

Analiza `registro4.vhd` y `registro4_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build registro4.vhd registro4_tb.vhd
```

Elabora `registro4_tb`:

```bash
ghdl -e --std=08 --workdir=build registro4_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build registro4_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
0
```

**Cómo se lee:** ni un fallo ni un `report`, y código 0. `clk` empieza en `'U'`, y `not 'U'` es
`'U'`: la línea del reloj asigna a `clk` el mismo valor que ya tiene, no hay cambio y nunca se vuelve
a evaluar. El testbench se queda esperando el primer `rising_edge(clk)` y la simulación termina porque
no queda nada que hacer. En Surfer, `clk` es una línea de `U` desde 0 ns. **Lo que delata el fallo es
que falta el mensaje final** `registro4: 7 casos OK`: un 0 sin ese mensaje no es un éxito.

Deja la línea como estaba:

```vhdl
  signal clk : std_logic := '0';              -- ¡con valor inicial! (not 'U' = 'U')
```

### 6 — Romper: `process (clk)` sin `rising_edge`

Otra trampa real: pensar que la [lista de sensibilidad](../glosario/03-combinacional.md#lista-de-sensibilidad) ya basta para que el proceso «sea de reloj».
En `registro4.vhd`, sustituye el proceso por esta versión sin el `if rising_edge(clk)`:

```vhdl
  registro: process (clk)
  begin
    if rst = '1' then                         -- SIN "if rising_edge(clk)"
      q <= (others => '0');
    elsif en = '1' then
      q <= d;
    end if;
  end process registro;
```

Reanaliza el diseño y el testbench, elabora y simula:

```bash
ghdl -a --std=08 --workdir=build registro4.vhd registro4_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build registro4_tb
```

```bash
ghdl -r --std=08 --workdir=build registro4_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
registro4_tb.vhd:44:7:@11ns:(assertion error): caso 1: en el flanco de bajada se esperaba q=UUUU (sin cambios), pero el circuito da q=0000
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** el proceso despierta con **cada** cambio de `clk`, al subir y al bajar, y sin el
filtro de `rising_edge` hace su trabajo las dos veces. El testbench lo pilla en el primer flanco de
bajada (10 ns): `q` ya se ha puesto a `0000` medio ciclo antes de tiempo. La lista de sensibilidad
**despierta**; `rising_edge` **filtra**.

Vuelve a dejar el diseño como estaba:

```bash
# Recupera registro4.vhd del repositorio
git checkout -- registro4.vhd
```

### 7 — Romper: la carga fuera del `if rising_edge`

Una variante más sutil: el reset dentro del flanco, pero la carga fuera. En `registro4.vhd`, sustituye
el proceso por este:

```vhdl
  registro: process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        q <= (others => '0');
      end if;
    end if;
    if en = '1' then                          -- la carga, FUERA del "if rising_edge"
      q <= d;
    end if;
  end process registro;
```

Reanaliza, elabora y simula:

```bash
ghdl -a --std=08 --workdir=build registro4.vhd registro4_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build registro4_tb
```

```bash
ghdl -r --std=08 --workdir=build registro4_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
registro4_tb.vhd:44:7:@21ns:(assertion error): caso 2: en el flanco de bajada se esperaba q=0000 (sin cambios), pero el circuito da q=1010
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** el caso 1 (reset) pasa, porque el reset sigue dentro del flanco. En el caso 2, con
`en = 1`, la carga se ejecuta cada vez que el proceso despierta, también en el flanco de bajada de
20 ns, y `q` se adelanta medio ciclo. Además, como la carga va después del reset, si `rst` y `en`
valen 1 a la vez la carga «gana»: el caso 6 tampoco pasaría. **Solo lo que está dentro de
`rising_edge` son flip-flops normales.**

Recupera el diseño:

```bash
# Recupera registro4.vhd del repositorio
git checkout -- registro4.vhd
```

### 8 — Verlo en la placa virtual

Con el testbench en verde, monta el registro en la placa. La placa genera el reloj a cámara lenta:
2 flancos por segundo.

```bash
# Vuelve a la raíz del repositorio y arranca la placa (ficha: scripts/placa.sh)
cd /workspaces/vhdl-diseno-digital-101
scripts/placa.sh ejercicios/M04-01-registro
```

Ficha: [`scripts/placa.sh`](../comandos-lab.md#placa-sh) · Hoja: [placa virtual](../placa-virtual.md#pagina).

**Resultado esperado** (última línea de la terminal):

```text
     0.00ns INFO     cocotb.registro4                   Placa virtual de 'registro4' en http://localhost:8080  (Ctrl+C para parar)
```

Abre la pestaña **PUERTOS** (PORTS), puerto 8080 («Placa virtual»), **Abrir en el navegador**. En **ENTRADAS** hay un
pulsador `rst`, un interruptor `en` y cuatro interruptores `d`; en **SALIDAS**, cuatro LEDs `q`.

1. Al arrancar, `q` no tiene valor (nadie lo ha cargado). Mantén pulsado **rst** un momento: `q` pasa a 0.
2. Pon `d` = `1010` (10) y sube **en**: en el siguiente flanco, los LEDs de `q` muestran 10.
3. Baja **en** y cambia `d` a `0101` (5): `q` sigue en 10. El registro recuerda.
4. Vuelve a subir **en**: `q` pasa a 5.

En el **Osciloscopio**, `q` cambia siempre alineado con una subida de `clk`, aunque `d` lo muevas en
cualquier momento. Para terminar, `Ctrl+C` en la terminal. La placa enseña; el testbench con `assert`
garantiza.

### 9 — El esquema: cuatro flip-flops en una celda

Opcional: mira qué circuito sale del proceso. La [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) necesita el diseño analizado.

En la carpeta del ejercicio:

```bash
cd ejercicios/M04-01-registro
```

Analiza `registro4.vhd`:

```bash
ghdl -a --std=08 --workdir=build registro4.vhd
```

Sintetiza `registro4` a Verilog:

```bash
ghdl --synth --std=08 --workdir=build --out=verilog registro4 > build/registro4.v
yosys -q -p "read_verilog build/registro4.v; proc; opt; clean -purge; show -format svg -prefix build/registro4 registro4"
```

Lo que ha escrito la síntesis:

```bash
cat build/registro4.v
```

Ficha: [`ghdl --synth` + Yosys](../comandos-lab.md#ghdl-synth).

**Resultado esperado** (`build/registro4.v`):

```text
module registro4
  (input  clk,
   input  rst,
   input  en,
   input  [3:0] d,
   output [3:0] q);
  wire [3:0] n3_o;
  wire [3:0] n5_o;
  reg [3:0] n8_q;
  assign q = n8_q;
  /* registro4.vhd:31:7  */
  assign n3_o = en ? d : n8_q;
  /* registro4.vhd:29:7  */
  assign n5_o = rst ? 4'b0000 : n3_o;
  /* registro4.vhd:28:5  */
  always @(posedge clk)
    n8_q <= n5_o;
endmodule
```

**Cómo se lee:** `reg [3:0] n8_q` con `always @(posedge clk)` son los 4 flip-flops; delante, dos
[multiplexores](../glosario/03-combinacional.md#multiplexor): `en ? d : n8_q` (cargar o mantener) y `rst ? 0000 : …` (el reset gana). En
`build/registro4.svg`, [Yosys](../glosario/01-diseno-digital.md#yosys) junta todo en **una celda `$sdffe`** de 4 bits: *dff* = flip-flop D,
*s* = reset síncrono, *e* = enable.

## Comprueba tu entendimiento

**Lo que se mira en el flanco**
Abre `build/wave.ghw`, pon el cursor en 25 ns (flanco del caso 2) y después en 30 ns (flanco de bajada).
→ En 25 ns `q` pasa de `0000` a `1010`; en 30 ns no cambia nada.

**El enable**
En el testbench, mira los casos 3 y 4: `d` cambia y `en = 0`.
→ `q` sigue en `1010` en los dos, porque nadie lo asigna y un flip-flop conserva su valor.

**El reloj sin valor inicial**
Simula con `signal clk : std_logic;` y busca el mensaje final.
→ No aparece `registro4: 7 casos OK` y el código es 0: el testbench no ha llegado a probar nada.

## Investiga

¿Qué circuito sale de las dos versiones rotas de los pasos 6 y 7? La síntesis no mira la lista de
sensibilidad: mira el código. Aplica otra vez el cambio del paso 6 y sintetiza.

Sintetiza la versión sin rising_edge (paso 6):

```bash
ghdl -a --std=08 --workdir=build registro4.vhd
```

```bash
ghdl --synth --std=08 --workdir=build --out=verilog registro4 > build/registro4.v
```

```text
registro4.vhd:26:3:error: latch infered for net "q" (use --latches)
  registro: process (clk)
  ^
```

Sin `rising_edge` no hay flip-flop: la síntesis ve «si `rst` o `en`, asigna; si no, mantén», que es un
**[latch](../glosario/03-combinacional.md#latch)** (memoria sensible al nivel, no al flanco), y por defecto se niega. Con la versión del paso 7
sí sintetiza, pero la celda que dibuja Yosys es un **`$aldffe`** (un flip-flop con *carga asíncrona*
por `en`) y avisa con `Warning: Async reset value '\d' is not constant!`. En los dos casos, lo que
simulas y lo que se fabricaría ya no coinciden. Recupera el diseño al acabar:

```bash
# Recupera registro4.vhd del repositorio
git checkout -- registro4.vhd
```

## Experimenta

Antes de cambiar nada, **predice**: si en el caso 6 del testbench pones `en = '0'` (`probar('1', '0',
"1111", "0000");`), ¿pasa? El reset síncrono está en la primera rama del `if`, antes de mirar `en`.
Compruébalo: el testbench sigue diciendo `registro4: 7 casos OK`. El reset no depende del enable.
Vuelve a dejarlo como estaba.

## Mejora

El testbench solo comprueba `q` en dos instantes por ciclo. Añade al final de la lista un caso que
pruebe que el reset también funciona con `en = 0` y `d` distinto de 0:

```vhdl
    probar('1', '0', "0110", "0000");         -- 8 reset con en = 0
```

Cambia el mensaje final a `"registro4: 8 casos OK"` y simula: pasa, y ahora la especificación dice
explícitamente algo que antes solo se suponía.

## Constrúyelo tú: tu propio registro de desplazamiento

**Qué está pasando:** `registro4` carga los 4 bits a la vez. Un **registro de desplazamiento** recibe
**un bit por flanco** y lo mete por un extremo mientras el resto se corre una posición: así se
convierte un dato serie (un bit tras otro, como en un UART o un SPI) en un dato paralelo. Lo vas a
escribir tú, con la decisión de diseño ya tomada: **el bit nuevo entra por la derecha** (por `q(0)`),
los demás suben una posición y `q(3)` se pierde. Lo escribes en dos partes, como se describen los
[circuitos secuenciales](../glosario/01-diseno-digital.md#combinacional-secuencial): los flip-flops que guardan (`r`) y la lógica combinacional que calcula lo que
guardarán en el siguiente flanco (`siguiente`).

**Cómo se trabaja en cada paso:**

1. Lees para qué es el paso y qué hace el bloque.
2. Copias el bloque y lo pegas en el fichero, **debajo del comentario de ese paso** (`-- --- PASO N …`), en lugar de la línea `-- (pega aquí el bloque del paso N)`.
3. Guardas y vuelves a simular con los mismos comandos. La salida cambia paso a paso: cada vez fallan menos casos.

### 1 — Abrir el esqueleto y simularlo tal cual

**Para qué:** tener la especificación funcionando contra un diseño vacío, para ver qué exige.

**Qué ocurre:** abres [`construye/M04-01-registro/desplazamiento4.vhd`](../../construye/M04-01-registro/desplazamiento4.vhd).
Tiene la entidad completa (`clk`, `rst`, `din`, `q`) y una arquitectura vacía con un hueco por paso.
El testbench [`desplazamiento4_tb.vhd`](../../construye/M04-01-registro/desplazamiento4_tb.vhd) mete
la secuencia 1, 0, 1, 1, 0 después de un reset y espera `0001`, `0010`, `0101`, `1011`, `0110`.
Lo simulas sin tocar nada.

Desde la raíz del repositorio, entra en la carpeta de la pieza:

```bash
cd /workspaces/vhdl-diseno-digital-101/construye/M04-01-registro
mkdir -p build
```

Analiza `desplazamiento4.vhd` y `desplazamiento4_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build desplazamiento4.vhd desplazamiento4_tb.vhd
```

Elabora `desplazamiento4_tb`:

```bash
ghdl -e --std=08 --workdir=build desplazamiento4_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build desplazamiento4_tb --assert-level=error --wave=build/wave.ghw
```

**Resultado esperado:**

```text
desplazamiento4_tb.vhd:35:7:@16ns:(assertion error): flanco 1: rst=1 din=1: se esperaba q=0000, pero el circuito da q=UUUU
ghdl:error: assertion failed
ghdl:error: simulation failed
```

**Cómo se lee:** `q` no está conectado a nada y vale `UUUU`; falla el primer caso, el reset.

### 2 — Las señales internas

**Para qué:** tener dónde guardar los 4 bits y dónde calcular los siguientes.

**Qué ocurre:** declaras dos señales en la zona de declaraciones de la arquitectura (antes de `begin`).
Hacen falta porque `q` es una salida: el registro tiene que leer su propio valor para desplazarlo, y
eso se hace con una [señal interna](../glosario/02-lenguaje-vhdl.md#senal-interna).

Pega debajo de `-- --- PASO 2`:

```vhdl
  signal r         : std_logic_vector(3 downto 0);   -- lo que guardan los 4 flip-flops
  signal siguiente : std_logic_vector(3 downto 0);   -- lo que guardarán en el próximo flanco
```

**Resultado esperado** (igual que antes):

```text
desplazamiento4_tb.vhd:35:7:@16ns:(assertion error): flanco 1: rst=1 din=1: se esperaba q=0000, pero el circuito da q=UUUU
ghdl:error: assertion failed
ghdl:error: simulation failed
```

**Cómo se lee:** declarar una señal no crea ningún comportamiento: sin nadie que la asigne, `r` vale
`UUUU` y `q` sigue sin conectar.

### 3 — La salida

**Para qué:** conectar ya la salida a los flip-flops, para ver el registro en el testbench mientras
lo construyes.

**Qué ocurre:** una [asignación concurrente](../glosario/02-lenguaje-vhdl.md#asignacion-concurrente): `q` es siempre una copia de `r`.

Pega debajo de `-- --- PASO 3`:

```vhdl
  -- Salida: q es una copia de lo que guardan los flip-flops
  q <= r;
```

**Resultado esperado:**

```text
desplazamiento4_tb.vhd:35:7:@16ns:(assertion error): flanco 1: rst=1 din=1: se esperaba q=0000, pero el circuito da q=UUUU
ghdl:error: assertion failed
ghdl:error: simulation failed
```

**Cómo se lee:** el mismo fallo, pero ahora `q` sí está conectado: vale lo que `r`, que nadie asigna.

### 4 — El registro, con reset

**Para qué:** los 4 flip-flops: en cada flanco de subida, 0 si hay reset y, si no, `siguiente`.

**Qué ocurre:** un proceso síncrono, igual que el de `registro4`, pero sin enable: carga en todos los
flancos.

Pega debajo de `-- --- PASO 4`:

```vhdl
  -- Registro: 4 flip-flops que, en cada flanco de subida, guardan "siguiente" (o 0 con reset)
  registro: process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        r <= (others => '0');                 -- reset síncrono
      else
        r <= siguiente;                       -- lo que ha calculado la lógica del paso 5
      end if;
    end if;
  end process registro;
```

**Resultado esperado:**

```text
desplazamiento4_tb.vhd:35:7:@26ns:(assertion error): flanco 2: rst=0 din=1: se esperaba q=0001, pero el circuito da q=UUUU
ghdl:error: assertion failed
ghdl:error: simulation failed
```

**Cómo se lee:** el reset ya pasa (flanco 1). En el flanco 2, el registro guarda `siguiente`, que nadie
calcula todavía: `UUUU`.

### 5 — El desplazamiento

**Para qué:** calcular el siguiente valor: los 3 bits de abajo suben una posición y `din` entra por la
derecha.

**Qué ocurre:** una asignación concurrente con el operador de concatenación `&`, que pega vectores:
`r(2 downto 0)` (3 bits) `&` `din` (1 bit) da 4 bits, con `din` en la posición 0.

Pega debajo de `-- --- PASO 5`:

```vhdl
  -- Desplazamiento (combinacional): r(2..0) sube una posición y din entra por la derecha
  --   r = 0101, din = 1  ->  siguiente = 101 & 1 = 1011     (el 0 de arriba se pierde)
  siguiente <= r(2 downto 0) & din;
```

**Resultado esperado:**

```text
desplazamiento4_tb.vhd:54:5:@86ns:(report note): desplazamiento4: 7 casos OK
```

**Cómo se lee:** los 7 casos pasan. El registro guarda en el flanco y la lógica combinacional calcula
entre flancos: es el patrón de todo circuito secuencial. Si el bit tuviera que entrar por la izquierda,
solo cambiaría esta línea (`siguiente <= din & r(3 downto 1);`) y el testbench, que es la
especificación de «entra por la derecha», fallaría. Para verlo en la placa:

```bash
# Desde la raíz del repositorio: rst pulsador, din interruptor, q en 4 LEDs
cd /workspaces/vhdl-diseno-digital-101
scripts/placa.sh construye/M04-01-registro
```

Con `din` a 1, en cada flanco se enciende un LED más por la derecha (1, 3, 7, 15); con `din` a 0, los
unos se van corriendo a la izquierda y desaparecen.

## Reto

### 1 — Un reset asíncrono

**La situación:** un compañero propone cambiar el reset del registro por uno **asíncrono**, «para que
reaccione antes al botón», y asegura que el testbench seguirá pasando porque el reset sigue poniendo
`q` a 0.

**Qué haces:** en `ejercicios/M04-01-registro/registro4.vhd`, cambia el proceso a la forma de reset
asíncrono y simula con el testbench sin tocarlo.

**Pistas:** el reset asíncrono va **fuera** del `rising_edge` y antes que él (`if rst = '1' then …
elsif rising_edge(clk) then …`), y `rst` tiene que estar en la lista de sensibilidad.

**Lo que buscas:** saber si el testbench acepta el cambio y, si no, qué caso lo rechaza y por qué.

<details>
<summary>Ver solución</summary>

```vhdl
  registro: process (clk, rst)                -- rst también despierta al proceso
  begin
    if rst = '1' then
      q <= (others => '0');                   -- reset ASÍNCRONO: no espera al flanco
    elsif rising_edge(clk) then
      if en = '1' then
        q <= d;
      end if;
    end if;
  end process registro;
```

```text
registro4_tb.vhd:44:7:@11ns:(assertion error): caso 1: en el flanco de bajada se esperaba q=UUUU (sin cambios), pero el circuito da q=0000
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

El compañero se equivoca: `q` se pone a 0 en cuanto `rst` sube (en 6 ns), sin esperar al flanco, y el
testbench, que exige que nada cambie entre flancos, lo rechaza. No es que el reset asíncrono esté mal:
es **otra especificación**. Si el proyecto lo quiere, se cambia el testbench a conciencia; no se cuela
un cambio de comportamiento diciendo que «hace lo mismo». Recupera el diseño con
`git checkout -- registro4.vhd`. **La regla:** síncrono o asíncrono es una decisión de la
especificación; el testbench la fija y te avisa si alguien la cambia sin decirlo.

</details>

## Errores frecuentes

| Síntoma | Causa probable | Cómo arreglarlo |
|---------|----------------|-----------------|
| La simulación acaba con 0 y sin ningún mensaje | `clk` sin valor inicial: `not 'U'` = `'U'` | `signal clk : std_logic := '0';` |
| La simulación no termina nunca | El reloj no se para: falta `when not fin` o `fin <= true` | Reloj `clk <= not clk after T / 2 when not fin;` y `fin <= true;` al acabar |
| `q` cambia en el flanco de bajada | Falta `if rising_edge(clk)` o hay asignaciones fuera de él | Todo lo del registro, dentro de `if rising_edge(clk)` |
| `latch infered for net "q"` al sintetizar | Proceso sin `rising_edge` que no asigna en todas las ramas | Volver al proceso síncrono |
| `q` vale `UUUU` en las ondas al principio | Ningún flanco con reset o carga todavía | Es lo esperado: por eso se resetea |
| `unit entity "registro4" has not been analyzed` en `ghdl --synth` | Solo se ha hecho `ghdl -i`, no `ghdl -a` | `ghdl -a --std=08 --workdir=build registro4.vhd` antes de sintetizar |
| En «Constrúyelo tú», error de análisis en la línea de `signal` | Bloque del paso 2 pegado después de `begin` | Las declaraciones van antes de `begin` (hueco del paso 2) |

## Conclusiones

### Qué es un flip-flop y un registro

Un flip-flop D guarda un bit y solo lo cambia en el flanco de subida del reloj; un registro son N
flip-flops con el mismo reloj. En VHDL: lo asignado dentro de `if rising_edge(clk)` en un
`process (clk)`. Sin asignación en un flanco, mantiene: eso es la memoria.

### Cómo debe ser

| Requisito | En el lab |
|-----------|-----------|
| Proceso con `process (clk)` e `if rising_edge(clk)` | `registro4`, 1 celda `$sdffe` de 4 bits |
| Reset síncrono primero, después el enable | Caso 6: con `rst` y `en` a 1 gana el reset |
| `q` cambia solo en el flanco de subida | El testbench lo mira también en el flanco de bajada |
| Reloj del testbench con valor inicial y que se para al acabar | `:= '0'` y `when not fin` |

### Dónde se rompe y cómo lo has detectado

| Fallo | Cómo lo has visto | Qué provoca |
|-------|-------------------|-------------|
| `clk` sin valor inicial | Código 0 sin el mensaje `7 casos OK` | El testbench no prueba nada y parece que pasa |
| Sin `rising_edge` | `caso 1: en el flanco de bajada…` a los 11 ns | Cambia en los dos flancos; la síntesis da un latch |
| Carga fuera del `rising_edge` | `caso 2: en el flanco de bajada…` a los 21 ns | Carga en los dos flancos y por encima del reset; `$aldffe` |
| Reset asíncrono sin decirlo | `caso 1` a los 11 ns | Otro comportamiento, otra especificación |

### Cómo se perfecciona

Un registro de verdad añade lo que pide su uso: el ancho como [generic](../glosario/04-secuencial.md#generic) (`N`), un valor de reset distinto
de 0, o el desplazamiento para convertir serie en paralelo. La estructura no cambia: flip-flops que
guardan en el flanco y lógica que calcula lo siguiente, con un testbench que mire también entre flancos.

### En una frase

> 🔑 Lo que se asigna dentro de `rising_edge(clk)` son flip-flops: guardan en el flanco de subida y en ningún otro momento.
