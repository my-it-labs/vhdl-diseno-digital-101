# Lab — Contador

[← Página anterior](01-lab-registro.md) · [Siguiente página →](03-lab-temporizacion.md)

En este lab practicas el **[contador](../glosario/04-secuencial.md#contador) síncrono** con un contador binario de 4 bits con reset y [enable](../glosario/04-secuencial.md#enable)
(`contador4`), en `ejercicios/M04-02-contador/`. Compruebas que [desborda](../glosario/04-secuencial.md#desbordamiento) solo (15 + 1 = 0), lo rompes
con los tipos (sin `numeric_std`, con `integer`) y quitándole el enable, y lo ves contar en la placa
virtual. Después escribes tú un contador de décadas (0 a 9) con una salida para encadenarlo.

### Objetivo

Comprender qué es un contador síncrono: cómo funciona, cómo debe ser, cómo se detectan sus
debilidades y cómo se mejora.

### Punto de partida

- Codespace del curso abierto, con la terminal en `/workspaces/vhdl-diseno-digital-101`.
- Ejercicio: `ejercicios/M04-02-contador/`, con `contador4.vhd`, `contador4_tb.vhd` y `placa.yaml`.

Deja la carpeta del ejercicio como en el repositorio:

```bash
git checkout -- ejercicios/M04-02-contador
```

Entra en la carpeta del ejercicio:

```bash
cd ejercicios/M04-02-contador
```

### Qué está pasando

Un contador es un [registro](../glosario/04-secuencial.md#registro) que, en cada flanco, guarda **su propio valor más uno**. Está en casi todo:
cuenta pulsos de un sensor, ciclos de [reloj](../glosario/04-secuencial.md#reloj) para medir tiempo, direcciones de una memoria que se
recorre o los segundos de un reloj de pared. El de este lab tiene 4 bits, así que cuenta de 0 a 15 y
después vuelve a 0 sin que nadie se lo diga: la aritmética de un `unsigned` de 4 bits es **modular**,
igual que el cuentakilómetros de un coche que pasa de 99999 a 00000.

| En un circuito real | En este lab |
|---------------------|-------------|
| El reloj de la placa | `clk`, 10 ns de periodo |
| El botón de reset | `rst`, síncrono |
| «Cuenta ahora» (un pulso de un sensor, un [tick](../glosario/04-secuencial.md#tick) de tiempo) | `en`: con 1 cuenta, con 0 se para |
| Los [flip-flops](../glosario/04-secuencial.md#flip-flop-d) del contador | `cuenta`, `unsigned(3 downto 0)`: 4 flip-flops |
| El sumador que calcula el siguiente valor | `cuenta + 1`, de `numeric_std` |

### 1 — Leer el testbench: la especificación

Abre [`contador4_tb.vhd`](../../ejercicios/M04-02-contador/contador4_tb.vhd). En vez de una tabla de
casos, es una secuencia de flancos: después de cada uno comprueba `q`.

```vhdl
flanco("reset", 0);                     -- rst = 1: q a 0

rst <= '0';
en  <= '1';
for i in 1 to 16 loop                   -- 1, 2, ... 15, 0: el flanco 16 desborda
  flanco("cuenta, flanco " & to_string(i), i mod 16);
end loop;
flanco("cuenta, flanco 17", 1);         -- y sigue contando desde 0

en <= '0';                              -- enable a 0: debe mantenerse
for i in 1 to 3 loop
  flanco("en=0, flanco " & to_string(i), 1);
end loop;

rst <= '1';                             -- reset en mitad de la cuenta
flanco("reset otra vez", 0);
```

La especificación dice: desborda en el flanco 16 (`16 mod 16 = 0`), con `en = 0` se queda quieto, y
el reset funciona también a mitad de cuenta. El procedimiento `flanco` escribe los valores como
`1 (0001)`: decimal y bits.

### 2 — Leer el diseño

Abre [`contador4.vhd`](../../ejercicios/M04-02-contador/contador4.vhd):

```vhdl
use ieee.numeric_std.all;                   -- unsigned y su "+"
...
signal cuenta : unsigned(3 downto 0) := (others => '0');   -- 4 flip-flops
...
if rising_edge(clk) then
  if rst = '1' then
    cuenta <= (others => '0');          -- reset síncrono
  elsif en = '1' then
    cuenta <= cuenta + 1;               -- 15 + 1 = 0: un unsigned de 4 bits no tiene más
  end if;                               -- si en = '0', cuenta conserva su valor: memoria
end if;
...
q <= cuenta;                              -- la salida es lo que guardan los flip-flops
```

`cuenta + 1` lee el valor guardado (el de antes del flanco) y el resultado se guarda en el flanco.
No hay «bucle» que cuente: hay un sumador combinacional entre la salida de los flip-flops y su
entrada.

### 3 — Simular

GHDL no crea la carpeta de trabajo:

```bash
mkdir -p build
```

Analiza `contador4.vhd` y `contador4_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build contador4.vhd contador4_tb.vhd
```

Elabora `contador4_tb`:

```bash
ghdl -e --std=08 --workdir=build contador4_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build contador4_tb --assert-level=error --wave=build/wave.ghw
echo $?   # 0 = todo bien
```

Fichas: [`ghdl -a`](../comandos-lab.md#ghdl-a) · [`ghdl -e`](../comandos-lab.md#ghdl-e) · [`ghdl -r`](../comandos-lab.md#ghdl-r).

**Resultado esperado:**

```text
contador4_tb.vhd:64:5:@226ns:(report note): contador4: 22 flancos OK
0
```

22 flancos comprobados: el reset, 17 de cuenta, 3 con el enable a 0 y el reset final.

### 4 — Ver el desbordamiento en las ondas

Abre `build/wave.ghw` en [Surfer](../glosario/01-diseno-digital.md#surfer) ([abrir](../surfer.md#abrir)) y añade, desde `contador4_tb`, `clk`,
`rst`, `en` y `q` ([añadir señales](../surfer.md#anadir-senales)). `q` es `unsigned` y Surfer ya lo escribe
en decimal; si no, clic derecho en `q` → **Format** → **Unsigned** ([formato de bus](../surfer.md#formato-bus)).
Pon el eje en ns: **Settings** → **Time unit** → **ns**.

**Resultado esperado:** `q` sube de uno en uno en cada [flanco de subida](../glosario/04-secuencial.md#flanco-de-subida): 1 en 15 ns, 2 en 25 ns…
15 en 155 ns y **0 en 165 ns**, sin ningún cambio de `rst`. Pon `q` en **Binary** y mira ese flanco:
`1111` pasa a `0000`, los cuatro bits a la vez. A partir de 185 ns (`en = 0`) `q` se queda en 1
durante tres flancos, y en 215 ns el reset lo devuelve a 0.

![Ondas de contador4_tb con el cursor en 165 ns: q pasa de 15 a 0 sin que rst cambie; desde 185 ns, con en = 0, q se queda en 1](../img/M04-02-desbordamiento.png)

### 5 — Romper: el `+` sin `numeric_std`

Una trampa real: olvidar la [librería](../glosario/01-diseno-digital.md#libreria-work) que define `unsigned` y su suma. Comenta la línea del `use` en
`contador4.vhd`:

```vhdl
-- use ieee.numeric_std.all;
```

```bash
# Analiza otra vez
ghdl -a --std=08 --workdir=build contador4.vhd contador4_tb.vhd
echo $?
```

**Resultado esperado:**

```text
contador4.vhd:15:15:error: no declaration for "unsigned"
    q   : out unsigned(3 downto 0)          -- la cuenta, de 0 a 15
              ^
contador4.vhd:19:21:error: entity "contador4" was not analysed
architecture rtl of contador4 is
                    ^
1
```

**Cómo se lee:** `std_logic_1164` solo trae `std_logic` y `std_logic_vector`, que son bits sin
significado numérico. `unsigned`, `signed` y su `+` vienen de `numeric_std`. El primer error es el que
importa; el segundo es consecuencia (la entidad no se pudo analizar). Recupera la línea:

```bash
# Recupera contador4.vhd del repositorio
git checkout -- contador4.vhd
```

### 6 — Romper: un `integer` sin `range`

Contar con un `integer` parece más cómodo. Cambia en `contador4.vhd` estas tres líneas (la
declaración, el reset y la salida):

```vhdl
  signal cuenta : integer := 0;                  -- integer SIN range
...
        cuenta <= 0;                        -- reset síncrono
...
  q <= to_unsigned(cuenta, 4);
```

Reanaliza, elabora y simula:

```bash
ghdl -a --std=08 --workdir=build contador4.vhd contador4_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build contador4_tb
```

```bash
ghdl -r --std=08 --workdir=build contador4_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
../../src/ieee2008/numeric_std-body.vhdl:3089:7:@165ns:(assertion warning): NUMERIC_STD.TO_UNSIGNED: vector truncated
../../src/ieee2008/numeric_std-body.vhdl:3089:7:@175ns:(assertion warning): NUMERIC_STD.TO_UNSIGNED: vector truncated
contador4_tb.vhd:64:5:@226ns:(report note): contador4: 22 flancos OK
0
```

**Cómo se lee:** el [testbench](../glosario/01-diseno-digital.md#testbench) pasa, pero hay dos avisos. Al llegar al límite de `q` (en 165 ns),
`cuenta` no vuelve a 0: vale 16, y después 17. `to_unsigned(16, 4)` no cabe en 4 bits y se trunca
(16 = `10000` → `0000`): `q` parece correcto por casualidad. Un `integer` sin `range` son **32 bits**;
lo ves en [Investiga](#investiga). Recupera el diseño:

```bash
# Recupera contador4.vhd del repositorio
git checkout -- contador4.vhd
```

### 7 — Romper: un `natural` con `range` que no da la vuelta

Ahora con el tamaño justo. Haz el mismo cambio del paso 6, pero con un rango:

```vhdl
  signal cuenta : natural range 0 to 15 := 0;  -- natural CON range
...
        cuenta <= 0;                        -- reset síncrono
...
  q <= to_unsigned(cuenta, 4);
```

Reanaliza, elabora y simula:

```bash
ghdl -a --std=08 --workdir=build contador4.vhd contador4_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build contador4_tb
```

```bash
ghdl -r --std=08 --workdir=build contador4_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
ghdl:error: bound check failure at contador4.vhd:30
ghdl:error: simulation failed
1
```

**Cómo se lee:** la línea 30 es `cuenta <= cuenta + 1;`. Con `cuenta = 15`, `15 + 1 = 16` no está en
`0 to 15`, y [GHDL](../glosario/01-diseno-digital.md#ghdl) para la simulación. Un `integer` con `range` **no desborda solo**, como un `unsigned`:
la vuelta hay que escribirla (lo haces en [Mejora](#mejora)). Recupera el diseño:

```bash
# Recupera contador4.vhd del repositorio
git checkout -- contador4.vhd
```

### 8 — Romper: quitar el enable

Quita la condición del enable: cambia `elsif en = '1' then` por `else`, de forma que cuente en todos
los flancos sin reset.

```vhdl
      if rst = '1' then
        cuenta <= (others => '0');          -- reset síncrono
      else                                  -- SIN mirar en
        cuenta <= cuenta + 1;
      end if;
```

Reanaliza, elabora y simula:

```bash
ghdl -a --std=08 --workdir=build contador4.vhd contador4_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build contador4_tb
```

```bash
ghdl -r --std=08 --workdir=build contador4_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
contador4_tb.vhd:40:7:@186ns:(assertion error): en=0, flanco 1: se esperaba q=1 (0001), pero el circuito da q=2 (0010)
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** los 17 flancos de cuenta pasan (con `en = 1` no hay diferencia); en el primero con
`en = 0`, el contador sigue y da 2. El enable es lo que permite **parar un contador sin parar el
reloj**: el reloj no se toca nunca. Recupera el diseño:

```bash
# Recupera contador4.vhd del repositorio
git checkout -- contador4.vhd
```

### 9 — Verlo contar en la placa virtual

En la placa, un paso son 10 ns (un ciclo) y van 4 pasos por segundo: el contador cuenta a cámara lenta.

```bash
# Desde la raíz del repositorio (ficha: scripts/placa.sh)
cd /workspaces/vhdl-diseno-digital-101
scripts/placa.sh ejercicios/M04-02-contador
```

Ficha: [`scripts/placa.sh`](../comandos-lab.md#placa-sh) · Hoja: [placa virtual](../placa-virtual.md#pagina).

**Resultado esperado** (última línea):

```text
     0.00ns INFO     cocotb.contador4                   Placa virtual de 'contador4' en http://localhost:8080  (Ctrl+C para parar)
```

Abre **PUERTOS** (PORTS) → puerto 8080 → **Abrir en el navegador**.

1. Con `en` abajo, `q` está quieto en 0.
2. Sube el interruptor **en**: los 4 LEDs de `q` cuentan en binario, cuatro valores por segundo
   (0001, 0010, 0011…), y el valor en `dec` sube hasta 15 y vuelve a 0.
3. Baja **en**: `q` se queda en el valor en que estaba.
4. Mantén pulsado **rst**: `q` vuelve a 0 en el siguiente flanco.

![Placa de contador4 con en arriba: los LEDs de q marcan 1101 (13) y el osciloscopio muestra q cambiando desde que sube en](../img/M04-02-placa-contando.png)

`Ctrl+C` en la terminal para terminar.

## Comprueba tu entendimiento

**El desbordamiento**
En Surfer, con `q` en **Unsigned**, pon el cursor en 165 ns.
→ `q` pasa de 15 a 0 sin que `rst` cambie.

**El enable**
Mira `q` entre 185 y 215 ns.
→ Se queda en 1 durante tres flancos: `en = 0` y nadie asigna `cuenta`.

**Los tipos**
Simula la versión con `natural range 0 to 15` sin la vuelta escrita.
→ `bound check failure at contador4.vhd:30`: un `natural` no da la vuelta solo.

## Investiga

¿Cuántos flip-flops cuesta cada forma de escribir el contador? Sintetiza el diseño original y cuenta
las celdas por ancho.

Analiza `contador4.vhd`:

```bash
ghdl -a --std=08 --workdir=build contador4.vhd
```

Sintetiza `contador4` a Verilog:

```bash
ghdl --synth --std=08 --workdir=build --out=verilog contador4 > build/contador4.v
```

Celdas del circuito, con su ancho en bits:

```bash
yosys -q -p "read_verilog build/contador4.v; proc; opt; clean -purge; tee -o /dev/stdout stat -width" | grep '\$'
```

Ficha: [`ghdl --synth` + Yosys](../comandos-lab.md#ghdl-synth).

**Resultado esperado** (diseño original):

```text
     $add_4                          1
     $sdffe_4                        1
```

Repite la [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) con el cambio del paso 6 (`integer` sin `range`):

```text
     $add_32                         1
     $sdffe_32                       1
```

Un sumador y un registro de 4 bits frente a un sumador y un registro de **32 bits**: el `integer`
sin `range` son 28 flip-flops que no sirven para nada (en este caso [Yosys](../glosario/01-diseno-digital.md#yosys) no los quita, porque el
diseño los usa para calcular `cuenta`). En el testbench no se nota; en una FPGA, sí.

## Experimenta

**Predice** antes de simular: si cambias `cuenta + 1` por `cuenta - 1` en `contador4.vhd`, ¿qué
caso falla primero y qué valor da? Después compruébalo con los comandos del paso 3.

```text
contador4_tb.vhd:40:7:@16ns:(assertion error): cuenta, flanco 1: se esperaba q=1 (0001), pero el circuito da q=15 (1111)
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

Desde 0, restar 1 da 15: la aritmética modular funciona también hacia abajo. Recupera el diseño con
`git checkout -- contador4.vhd`.

## Mejora

El `natural range 0 to 15` del paso 7 es una buena forma de escribir contadores si la vuelta se
escribe a mano. Haz el cambio del paso 7 (declaración, reset y salida) y cambia la cuenta por esta:

```vhdl
      elsif en = '1' then
        if cuenta = 15 then
          cuenta <= 0;                      -- la vuelta, escrita a mano
        else
          cuenta <= cuenta + 1;
        end if;
      end if;
```

Reanaliza, elabora y simula:

```bash
ghdl -a --std=08 --workdir=build contador4.vhd contador4_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build contador4_tb
```

```bash
ghdl -r --std=08 --workdir=build contador4_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
contador4_tb.vhd:64:5:@226ns:(report note): contador4: 22 flancos OK
0
```

Si lo sintetizas como en [Investiga](#investiga), el registro vuelve a ser de 4 bits (`$sdffe_4`): el
`range` le dice a la síntesis cuántos bits hacen falta. Con la vuelta escrita a mano puedes elegir el
final: es lo que haces en el contador de décadas de abajo. Recupera el diseño al acabar con
`git checkout -- contador4.vhd`.

## Constrúyelo tú: tu propio contador de décadas

**Qué está pasando:** `contador4` da la vuelta en 15 porque no tiene más bits. Un reloj, un
cronómetro o un [display](../glosario/03-combinacional.md#display-7-segmentos) decimal necesitan contar de 0 a 9 y volver a 0: un **contador de décadas**.
Además, para contar decenas hace falta saber cuándo dan la vuelta las unidades: la salida `fin` vale 1
cuando `q = 9` y `en = 1` («en el próximo flanco doy la vuelta»), y sirve de **enable** del contador de
las decenas. Lo escribes en dos partes: los flip-flops (`cuenta`) y la lógica que calcula el siguiente
valor (`siguiente`), con el último valor en una constante que podrás cambiar.

**Cómo se trabaja en cada paso:**

1. Lees para qué es el paso y qué hace el bloque.
2. Copias el bloque y lo pegas en el fichero, **debajo del comentario de ese paso** (`-- --- PASO N …`), en lugar de la línea `-- (pega aquí el bloque del paso N)`.
3. Guardas y vuelves a simular con los mismos comandos. La salida cambia paso a paso: cada vez fallan menos casos.

### 1 — Abrir el esqueleto y simularlo tal cual

**Para qué:** ver qué exige la especificación antes de escribir nada.

**Qué ocurre:** abres [`construye/M04-02-contador/contador10.vhd`](../../construye/M04-02-contador/contador10.vhd).
Trae la entidad (`clk`, `rst`, `en`, `q`, `fin`), la constante `ULTIMO := 9` y las señales `cuenta` y
`siguiente` declaradas, y un hueco por paso. El testbench
[`contador10_tb.vhd`](../../construye/M04-02-contador/contador10_tb.vhd) comprueba `q` y `fin` en cada
flanco: una vuelta completa, un reset a mitad y `en = 0` con `q = 9`. Lo simulas sin tocar nada.

Desde la raíz del repositorio, entra en la carpeta de la pieza:

```bash
cd /workspaces/vhdl-diseno-digital-101/construye/M04-02-contador
mkdir -p build
```

Analiza `contador10.vhd` y `contador10_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build contador10.vhd contador10_tb.vhd
```

Elabora `contador10_tb`:

```bash
ghdl -e --std=08 --workdir=build contador10_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build contador10_tb --assert-level=error --wave=build/wave.ghw
```

**Resultado esperado:**

```text
../../src/ieee2008/numeric_std-body.vhdl:1776:7:@6ns:(assertion warning): NUMERIC_STD."=": metavalue detected, returning FALSE
contador10_tb.vhd:41:7:@6ns:(assertion error): reset: se esperaba q=0 (0000) fin=0, pero el circuito da q=UUUU fin=U
ghdl:error: assertion failed
ghdl:error: simulation failed
```

**Cómo se lee:** ni `q` ni `fin` tienen quien los asigne: `UUUU` y `U` desde el primer flanco. El
aviso `metavalue detected` lo da la comparación `q = …` del testbench al encontrarse con `U`: es otra
señal de que la salida no tiene valor.

### 2 — El registro, con reset y enable

**Para qué:** los 4 flip-flops del contador y la salida `q`.

**Qué ocurre:** el mismo proceso que `contador4`, pero en vez de `cuenta + 1` guarda `siguiente`, que
calcularás en el paso 3.

Pega debajo de `-- --- PASO 2`:

```vhdl
  -- Registro: en cada flanco, 0 con reset; "siguiente" si en = '1'; si no, se mantiene
  registro: process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        cuenta <= (others => '0');            -- reset síncrono
      elsif en = '1' then
        cuenta <= siguiente;                  -- lo que calcula el paso 3
      end if;
    end if;
  end process registro;

  q <= cuenta;                                -- la salida es lo que guardan los flip-flops
```

**Resultado esperado:**

```text
contador10_tb.vhd:41:7:@6ns:(assertion error): reset: se esperaba q=0 (0000) fin=0, pero el circuito da q=0 (0000) fin=U
ghdl:error: assertion failed
ghdl:error: simulation failed
```

**Cómo se lee:** ahora `q` vale 0 tras el reset, pero el testbench compara `q` y `fin` a la vez y
`fin` sigue sin asignar (`U`): falla en el primer caso.

### 3 — El siguiente valor, con vuelta a 0

**Para qué:** que el contador sume uno y, después de `ULTIMO`, vuelva a 0.

**Qué ocurre:** una [asignación concurrente](../glosario/02-lenguaje-vhdl.md#asignacion-concurrente) condicional (`when … else`): si la cuenta está en el último
valor, el siguiente es 0; si no, uno más.

Pega debajo de `-- --- PASO 3`:

```vhdl
  -- Siguiente valor (combinacional): después de ULTIMO viene 0; si no, uno más
  siguiente <= (others => '0') when cuenta = ULTIMO else cuenta + 1;
```

**Resultado esperado:**

```text
contador10_tb.vhd:41:7:@6ns:(assertion error): reset: se esperaba q=0 (0000) fin=0, pero el circuito da q=0 (0000) fin=U
ghdl:error: assertion failed
ghdl:error: simulation failed
```

**Cómo se lee:** la salida no cambia, porque el testbench se para en el primer caso por culpa de
`fin`, que sigue a `U`. Con `--assert-level=error` manda el primer fallo: la cuenta con vuelta a 0 se
comprueba en cuanto `fin` exista, en el paso siguiente.

### 4 — La salida `fin`

**Para qué:** avisar cuando el contador va a dar la vuelta, para encadenar otro contador.

**Qué ocurre:** otra asignación concurrente. `fin` es combinacional: vale 1 **mientras** `q = 9` y
`en = 1`, sin esperar a ningún flanco.

Pega debajo de `-- --- PASO 4`:

```vhdl
  -- fin: estamos en el último valor y vamos a contar (combinacional)
  fin <= '1' when cuenta = ULTIMO and en = '1' else '0';
```

**Resultado esperado:**

```text
contador10_tb.vhd:71:5:@246ns:(report note): contador10: 15 flancos OK
```

**Cómo se lee:** los 15 flancos pasan. Para contar de 0 a 99, un segundo `contador10` con
`en => fin` del primero avanzaría justo en el flanco en que las unidades pasan de 9 a 0: los dos con el
mismo reloj, el segundo habilitado por el primero. En la placa (`scripts/placa.sh construye/M04-02-contador`
desde la raíz) el LED de `fin` se enciende mientras `q` está en 9 con `en` arriba.

### 5 — Decide tú: el último valor

**Para qué:** ver que el final del contador es una decisión, no una consecuencia de los bits.

**Qué ocurre:** **predice** antes qué caso fallará y con qué valor. Cambias `ULTIMO : natural := 9;`
por `ULTIMO : natural := 5;`, arriba de la arquitectura, y simulas.

**Resultado esperado** (líneas que cambian):

```text
contador10_tb.vhd:41:7:@56ns:(assertion error): flanco 5: se esperaba q=5 (0101) fin=0, pero el circuito da q=5 (0101) fin=1
ghdl:error: assertion failed
ghdl:error: simulation failed
```

**Cómo se lee:** en el flanco 5, `q = 5` es ahora el último valor y `fin` se adelanta a 1; el
testbench, que especifica un contador de décadas, lo rechaza. Con 4 bits puedes contar hasta
cualquier valor de 0 a 15 cambiando una constante. Vuelve a dejar `ULTIMO : natural := 9;`.

## Reto

### 1 — ¿Hace falta el reset si hay valor inicial?

**La situación:** en `contador4`, la señal `cuenta` ya se declara con `:= (others => '0')`. Un
compañero propone quitar el reset «porque el contador ya empieza en 0».

**Qué haces:** en `ejercicios/M04-02-contador/contador4.vhd`, quita la rama del reset (el `if rst = '1'
… elsif`) y deja solo la cuenta con enable. Simula con el testbench sin tocarlo.

**Pistas:** el proceso queda con un `if en = '1' then … end if;` dentro del `rising_edge`. Mira qué
casos del testbench usan `rst`.

**Lo que buscas:** saber si el valor inicial sustituye al reset.

<details>
<summary>Ver solución</summary>

```vhdl
  contador: process (clk)
  begin
    if rising_edge(clk) then
      if en = '1' then                      -- SIN reset: ya hay valor inicial
        cuenta <= cuenta + 1;
      end if;
    end if;
  end process contador;
```

```text
contador4_tb.vhd:40:7:@216ns:(assertion error): reset otra vez: se esperaba q=0 (0000), pero el circuito da q=1 (0001)
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

El primer caso («reset») pasa por casualidad: el valor inicial es 0 y `en` vale 0. El que falla es el
reset a mitad de cuenta: el valor inicial solo vale **al arrancar**; el botón de reset tiene que
funcionar en cualquier momento. Recupera el diseño con `git checkout -- contador4.vhd`. **La regla:**
un valor inicial no es un reset; si el diseño tiene que poder volver a un estado conocido, hace falta
la rama del reset.

</details>

## Errores frecuentes

| Síntoma | Causa probable | Cómo arreglarlo |
|---------|----------------|-----------------|
| `no declaration for "unsigned"` | Falta `use ieee.numeric_std.all;` | Añadirlo debajo de `use ieee.std_logic_1164.all;` |
| `bound check failure at …` al llegar al final | `natural range` sin vuelta escrita | `if cuenta = 15 then cuenta <= 0; else cuenta <= cuenta + 1; end if;` |
| `NUMERIC_STD.TO_UNSIGNED: vector truncated` | `integer` sin `range` que pasa de 15 | Usar `unsigned(3 downto 0)` o `natural range 0 to 15` |
| El contador no se para con `en = 0` | La cuenta no está condicionada por `en` | `elsif en = '1' then` |
| En Surfer `q` sale en hexadecimal (`F`, `A`…) | `q` declarada como `std_logic_vector` (un `unsigned` ya sale en decimal) | **Format** → **Unsigned** |
| En Surfer el eje dice `10000000 fs` | Unidad por defecto: femtosegundos | **Settings** → **Time unit** → **ns** |
| En «Constrúyelo tú», `fin` siempre `U` | Falta el bloque del paso 4 | Pegarlo debajo de `-- --- PASO 4` |

## Conclusiones

### Qué es un contador síncrono

Un registro que en cada flanco guarda su valor más uno (si el enable lo permite), con un sumador
combinacional entre su salida y su entrada. Con `unsigned` de N bits da la vuelta solo en `2^N - 1`;
con una comparación, en el valor que se elija.

### Cómo debe ser

| Requisito | En el lab |
|-----------|-----------|
| Tipo con el ancho justo: `unsigned(3 downto 0)` o `natural range 0 to 15` | `$sdffe_4` frente a `$sdffe_32` |
| Enable para parar sin tocar el reloj | 3 flancos con `en = 0` y `q` quieto |
| [Reset síncrono](../glosario/04-secuencial.md#reset-sincrono) que funciona a mitad de cuenta | «reset otra vez» a los 216 ns |
| La vuelta, implícita (`unsigned`) o escrita (`natural`, décadas) | 15 → 0 en 165 ns; 9 → 0 en el contador de décadas |

### Dónde se rompe y cómo lo has detectado

| Fallo | Cómo lo has visto | Qué provoca |
|-------|-------------------|-------------|
| Sin `numeric_std` | `no declaration for "unsigned"` | No analiza |
| `integer` sin `range` | Avisos `vector truncated`; el testbench pasa | 32 flip-flops; acierta por casualidad |
| `natural range` sin vuelta | `bound check failure at contador4.vhd:30` | La simulación se para en 15 |
| Sin enable | `en=0, flanco 1: … da q=2` | No se puede parar |
| Sin reset | `reset otra vez: … da q=1` | No se puede volver a 0 en marcha |

### Cómo se perfecciona

El número de bits y el último valor van como [generics](../glosario/04-secuencial.md#generic) (`N`, `ULTIMO`), y las salidas como `fin`
permiten encadenar contadores con un único reloj: unidades, decenas, minutos. Es la misma pieza que
mide el tiempo en el siguiente lab.

### En una frase

> 🔑 Un contador es un registro que guarda «lo de antes más uno»: el ancho del tipo decide dónde da la vuelta y el enable decide cuándo cuenta.
