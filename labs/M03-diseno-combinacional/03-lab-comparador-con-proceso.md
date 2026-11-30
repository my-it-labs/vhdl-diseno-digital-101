# Lab — Comparador con un proceso

[← Página anterior](02-lab-decodificador-7-segmentos.md) · [Siguiente página →](../M04-diseno-secuencial/README.md)

En este lab practicas el **[proceso combinacional](../glosario/03-combinacional.md#proceso-combinacional)**, `process(all)`, y su trampa más conocida: el
**[latch](../glosario/03-combinacional.md#latch) involuntario**. El ejercicio es un [comparador](../glosario/03-combinacional.md#comparador) de 4 bits [sin signo](../glosario/02-lenguaje-vhdl.md#unsigned-signed) (`comparador4.vhd`) con tres
salidas, `igual`, `mayor` y `menor`, descrito con [valores por defecto](../glosario/03-combinacional.md#valor-por-defecto) e `if/elsif`, y un [testbench](../glosario/01-diseno-digital.md#testbench)
exhaustivo de 256 casos con un [modelo de referencia](../glosario/06-simulacion.md#modelo-de-referencia). Carpeta: `ejercicios/M03-03-comparador-con-proceso/`.
Al final construyes tú un [codificador de prioridad](../glosario/03-combinacional.md#codificador-de-prioridad).

### Objetivo

Comprender qué es un proceso combinacional y por qué aparece un latch involuntario: cómo funciona, cómo
debe ser, cómo se detectan sus debilidades y cómo se mejora.

### Punto de partida

- Codespace del curso abierto, con la terminal en la raíz del repositorio.
- Ejercicio: `ejercicios/M03-03-comparador-con-proceso/`, con `comparador4.vhd`, `comparador4_tb.vhd` y `placa.yaml`.

Vuelve al estado de partida si has tocado algo:

```bash
git checkout -- ejercicios/M03-03-comparador-con-proceso
```

Entra en la carpeta:

```bash
cd ejercicios/M03-03-comparador-con-proceso
```

### Qué está pasando

Un **comparador** dice si un número es igual, mayor o menor que otro. Está en el termostato que compara
la temperatura con la consigna, en el [contador](../glosario/04-secuencial.md#contador) que compara su cuenta con un límite, en el [PWM](../glosario/04-secuencial.md#pwm) que
compara un contador con un umbral. Es combinacional: la respuesta depende solo de `a` y `b` de ahora.

Cuando la lógica tiene decisiones encadenadas (si…, si no si…), se escribe cómodamente en un **proceso**
con `if`. Pero un proceso no es un programa:

| Lo que parece | Lo que es |
|---------------|-----------|
| Un trozo de código que se ejecuta una vez, de arriba abajo | Una descripción que el simulador **reevalúa cada vez que cambia una señal de su lista** |
| `process(all)` es «ejecuta todo» | `all` = «despiértame cuando cambie **cualquier** señal que leo» (`a` y `b`) |
| Asignar dos veces una señal es un error | **Gana la última** asignación que se ejecuta: así funcionan los valores por defecto |
| Si no asigno una salida en una rama, «no pasa nada» | La salida tiene que **recordar** su valor: el circuito necesita memoria, un **latch** |

```text
       ┌───────────────┐
a ─4─▶│               ├─▶ igual
       │  comparador4  ├─▶ mayor
b ─4─▶│               ├─▶ menor
       └───────────────┘
```

### 1 — Leer el testbench: la especificación

Abre [`comparador4_tb.vhd`](../../ejercicios/M03-03-comparador-con-proceso/comparador4_tb.vhd). Prueba
las 16 × 16 = 256 parejas con dos bucles anidados (`a` por fuera, `b` por dentro). Lo esperado lo
calcula un **modelo de referencia** con enteros, que no se puede equivocar con los bits:

```vhdl
        -- Modelo de referencia: la comparación de números enteros
        ei := bit_de(i = j);  ema := bit_de(i > j);  eme := bit_de(i < j);
        assert igual = ei and mayor = ema and menor = eme
```

Si falla, el mensaje da `a`, `b` y las tres salidas, esperadas y obtenidas.

### 2 — Leer el diseño

Abre [`comparador4.vhd`](../../ejercicios/M03-03-comparador-con-proceso/comparador4.vhd):

```vhdl
  comparar: process(all)
  begin
    -- 1) Valores por defecto: así TODAS las salidas reciben valor en TODAS las ramas
    igual <= '0';
    mayor <= '0';
    menor <= '0';
    -- 2) Solo se sube a '1' la que toca (una señal asignada dos veces: gana la última)
    if a = b then
      igual <= '1';
    elsif a > b then
      mayor <= '1';
    else
      menor <= '1';
    end if;
  end process comparar;
```

Con `a = 9` y `b = 5`: las tres bajan a `'0'`, después `mayor` sube a `'1'`. La salida no «parpadea»: en
un proceso, las señales no cambian hasta que el proceso termina, y entonces cada una se queda con la
**última** asignación. `a` y `b` son `unsigned`: `>` los compara como números (necesita `numeric_std`).

### 3 — Simular

GHDL no crea la carpeta de trabajo:

```bash
mkdir -p build
```

Analiza el diseño y el testbench:

```bash
ghdl -a --std=08 --workdir=build comparador4.vhd comparador4_tb.vhd
```

Elabora:

```bash
ghdl -e --std=08 --workdir=build comparador4_tb
```

Simula los 256 casos:

```bash
ghdl -r --std=08 --workdir=build comparador4_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

Fichas: [`ghdl -a`](../comandos-lab.md#ghdl-a) · [`ghdl -e`](../comandos-lab.md#ghdl-e) · [`ghdl -r`](../comandos-lab.md#ghdl-r).

**Resultado esperado:**

```text
comparador4_tb.vhd:48:5:@2570ns:(report note): comparador4: 256 casos OK
simulation finished @2570ns
0
```

256 casos de 10 ns más el `wait for T` final: 2570 ns.

### 4 — Ver las ondas en Surfer

Abre `build/wave.ghw` ([cómo](../surfer.md#abrir)) y añade, desde `comparador4_tb`, `a`, `b`, `igual`,
`mayor` y `menor` ([añadir señales](../surfer.md#anadir-senales)). Pon `a` y `b` en **Unsigned**
([formato](../surfer.md#formato-bus)).

- En los primeros 160 ns, `a = 0` y `b` recorre 0…15: `igual` está a 1 solo en el primer caso y después
  `menor` a 1.
- Acércate hacia 1450 ns ([cursor y zoom](../surfer.md#cursores)): `a = 9`; con `b` de 0 a 8 sube
  `mayor`, con `b = 9` sube `igual` y de 10 a 15, `menor`.
- En cada instante hay **exactamente una** salida a 1.

```bash
# Abre las ondas
code build/wave.ghw
```

### 5 — Ver el esquema con Yosys

Sintetiza el comparador ([ficha](../comandos-lab.md#ghdl-synth)).

```bash
# Sintetiza, dibuja y cuenta celdas
ghdl --synth --std=08 --workdir=build --out=verilog comparador4 > build/comparador4.v
yosys -q -p "read_verilog build/comparador4.v; proc; opt; clean -purge; show -format svg -prefix build/comparador4 comparador4"
yosys -p "read_verilog build/comparador4.v; proc; opt; clean -purge; stat" | grep -A4 "Number of cells"
```

**Resultado esperado:**

```text
   Number of cells:                  7
     $eq                             1
     $gt                             1
     $mux                            5
```

Un `$eq` (`a = b`), un `$gt` (`a > b`) y cinco `$mux` que eligen el `'0'` o el `'1'` de cada salida
según esas dos condiciones: el `if/elsif` se ha convertido en [multiplexores](../glosario/03-combinacional.md#multiplexor). **No hay ningún latch**:
gracias a los valores por defecto, las tres salidas tienen valor en todos los caminos. Abre
`build/comparador4.svg` para verlo.

### 6 — Romper: olvidar una salida en una rama (latch)

Ahora la trampa real. Quita los valores por defecto y haz que cada rama asigne «lo suyo», olvidando
`igual` en la rama del `elsif`. Sustituye el cuerpo del proceso por esto:

```vhdl
    -- (sin valores por defecto: cada rama asigna lo suyo... ¿todas?)
    if a = b then
      igual <= '1';
      mayor <= '0';
      menor <= '0';
    elsif a > b then
      mayor <= '1';
      menor <= '0';               -- ¿y igual? En esta rama nadie la asigna
    else
      igual <= '0';
      mayor <= '0';
      menor <= '1';
    end if;
```

Primero, la simulación.

Reanaliza diseño y testbench, elabora y simula:

```bash
ghdl -a --std=08 --workdir=build comparador4.vhd comparador4_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build comparador4_tb
```

```bash
ghdl -r --std=08 --workdir=build comparador4_tb --assert-level=error
echo $?
```

**Resultado esperado:**

```text
comparador4_tb.vhd:48:5:@2570ns:(report note): comparador4: 256 casos OK
simulation finished @2570ns
0
```

**Pasa.** Los 256 casos. Y el diseño está mal. Ahora, la [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis):

```bash
# Sintetiza la versión sin valores por defecto
ghdl --synth --std=08 --workdir=build --out=verilog comparador4 > build/comparador4.v
```

**Resultado esperado:**

```text
comparador4.vhd:20:3:error: latch infered for net "igual" (use --latches)
  comparar: process(all)
  ^
```

[GHDL](../glosario/01-diseno-digital.md#ghdl) lo ve: en la rama `a > b`, `igual` no recibe valor, así que el circuito tiene que **recordar** el
que tenía. Eso es un **latch**, un elemento de memoria que no querías en un [circuito combinacional](../glosario/01-diseno-digital.md#combinacional-secuencial). Si le
dices que lo aceptas (`--latches`), su netlist interna muestra la celda:

```bash
# Netlist propia de GHDL, aceptando el latch: busca la celda de memoria
ghdl --synth --std=08 --workdir=build --latches --out=raw comparador4 | grep dlatch
```

**Resultado esperado:**

```text
    %23:$q{n10w1} := $dlatch{i10} (
```

Un `$dlatch` que alimenta `igual`. Con el esquema de [Yosys](../glosario/01-diseno-digital.md#yosys) hay una sorpresa: el Verilog que escribe GHDL
para el latch (`always @(n22_o) n23_q <= n15_o;`) Yosys 0.33 no lo reconoce como latch y lo dibuja como
un cable:

```bash
# Verilog con el latch aceptado, y lo que entiende Yosys de él
ghdl --synth --std=08 --workdir=build --latches --out=verilog comparador4 > build/comparador4.v
yosys -p "read_verilog build/comparador4.v; proc; opt; clean -purge; stat" | grep "latch inferred"
```

**Resultado esperado:**

```text
No latch inferred for signal `\comparador4.\n23_q' from process `\comparador4.$proc$build/comparador4.v:39$10'.
```

Así que el esquema **no** es la herramienta que te avisa aquí: el aviso fiable es el `error: latch infered`
de `ghdl --synth`. La [placa virtual](../glosario/01-diseno-digital.md#placa-virtual), que sintetiza sin `--latches`, dirá `>> (no se pudo generar el esquema)`.

### 7 — ¿Por qué el testbench no lo vio?

El latch solo se nota si `igual` estaba a 1 justo antes de un caso `a > b`: hace falta pasar de `a = b`
a `a > b` sin un caso `a < b` en medio. Con `a` por fuera y `b` por dentro, después de `a = b` siempre
viene `b = a + 1` (menor), que pone `igual` a 0. El orden de los casos esconde el fallo.

Míralo en la placa, que no sigue ningún orden: arranca la versión con latch.

```bash
# Desde la raíz del repositorio
cd ../..
scripts/placa.sh ejercicios/M03-03-comparador-con-proceso
```

**Resultado esperado** (la línea del esquema y la última):

```text
>> (no se pudo generar el esquema)
     0.00ns INFO     cocotb.comparador4                 Placa virtual de 'comparador4' en http://localhost:8080  (Ctrl+C para parar)
```

En **ENTRADAS** pon `a = 5`, `b = 5`: luce `igual`. Ahora sube `a` a 6: lucen **`igual` y `mayor` a la
vez**. Pon `a = 3` (luce `menor`) y vuelve a `a = 6`: ahora solo `mayor`. **La misma entrada, `a = 6` y
`b = 5`, da dos salidas distintas según lo que había antes**: eso es memoria, y un comparador no debería
tenerla. Para con `Ctrl+C`.

Arregla el diseño (vuelve a poner los valores por defecto) y comprueba que la síntesis no protesta.

Vuelve al diseño original y sintetiza (sin mensajes = sin latch):

```bash
git checkout -- ejercicios/M03-03-comparador-con-proceso/comparador4.vhd
cd ejercicios/M03-03-comparador-con-proceso
```

```bash
ghdl -a --std=08 --workdir=build comparador4.vhd comparador4_tb.vhd
```

```bash
ghdl --synth --std=08 --workdir=build --out=verilog comparador4 > build/comparador4.v
echo $?
```

**Resultado esperado:**

```text
0
```

### 8 — Romper: la lista de sensibilidad incompleta

Con el diseño ya correcto, cambia la cabecera del proceso `process(all)` por `process(a)`: el proceso solo
«despierta» cuando cambia `a`.

```vhdl
  comparar: process(a)            -- lista incompleta: falta b
```

Reanaliza, elabora y simula:

```bash
ghdl -a --std=08 --workdir=build comparador4.vhd comparador4_tb.vhd
echo $?
```

```bash
ghdl -e --std=08 --workdir=build comparador4_tb
```

```bash
ghdl -r --std=08 --workdir=build comparador4_tb --assert-level=error
echo $?
```

**Resultado esperado:**

```text
0
comparador4_tb.vhd:37:9:@20ns:(assertion error): a=0 b=1: se esperaba igual=0 mayor=0 menor=1, pero el circuito da igual=1 mayor=0 menor=0
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

El análisis no dice nada (`0`). En la simulación, `b` pasa de 0 a 1 pero el proceso no se reevalúa y las
salidas se quedan con lo de `0 = 0`. La síntesis, en cambio, **ignora** la [lista de sensibilidad](../glosario/03-combinacional.md#lista-de-sensibilidad):

```bash
# El circuito sintetizado es el mismo que con process(all)
ghdl --synth --std=08 --workdir=build --out=verilog comparador4 > build/comparador4.v
echo $?
```

**Resultado esperado:**

```text
0
```

GHDL sintetiza sin avisar y el Verilog sale idéntico (salvo comentarios) al de `process(all)`: el circuito
real compararía bien, pero tu simulación **no se parece** al circuito. Por eso en [VHDL-2008](../glosario/02-lenguaje-vhdl.md#vhdl-2008), para lógica
combinacional, se escribe siempre `process(all)`. Deja el fichero como estaba:

```bash
# Vuelve al diseño original
git checkout -- comparador4.vhd
```

### 9 — Míralo en la placa virtual (correcto)

Con el diseño original, arranca la placa desde la raíz del repositorio.

```bash
# Desde la raíz del repositorio  (ficha: ../comandos-lab.md#placa-sh)
cd ../..
scripts/placa.sh ejercicios/M03-03-comparador-con-proceso
```

Pon `a = 9`, `b = 5`: luce `mayor`. Pon `a = 5`: `igual`. Pon `a = 3`: `menor`. Vuelve a `a = 6` desde
cualquier sitio: siempre `mayor`, solo. En **Esquema sintetizado (Yosys)** aparecen el `$eq`, el `$gt` y
los `$mux` del paso 5. La placa enseña; el testbench con `assert` garantiza (y el paso 7 ha enseñado que
el testbench garantiza **lo que prueba**).

## Comprueba tu entendimiento

**Un valor por defecto evita el latch**
Quita solo la línea `igual <= '0';` de los valores por defecto y sintetiza con `ghdl --synth`.
→ `error: latch infered for net "igual" (use --latches)`: con el `if/elsif`, `igual` vuelve a quedarse
sin valor en dos ramas.

**Gana la última**
Con el diseño original, explica por qué `mayor` no vale `'0'` con `a = 9`, `b = 5` si hay un `mayor <= '0'`
al principio.
→ Porque dentro del proceso se ejecutan las dos asignaciones y la señal se queda con la última,
`mayor <= '1'`.

## Investiga

**¿Y si la versión con latch se prueba en otro orden?** El testbench es exhaustivo, pero un exhaustivo
también tiene un orden. Con la versión del paso 6 (sin valores por defecto), intercambia los bucles del
testbench: `b` por fuera y `a` por dentro.

```vhdl
    for j in 0 to 15 loop      -- ahora b va por fuera
      for i in 0 to 15 loop    -- y a por dentro
```

Reanaliza, elabora y simula:

```bash
ghdl -a --std=08 --workdir=build comparador4.vhd comparador4_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build comparador4_tb
```

```bash
ghdl -r --std=08 --workdir=build comparador4_tb --assert-level=error
```

**Resultado esperado:**

```text
comparador4_tb.vhd:37:9:@20ns:(assertion error): a=1 b=0: se esperaba igual=0 mayor=1 menor=0, pero el circuito da igual=1 mayor=1 menor=0
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

En el segundo caso: después de `0 = 0` viene `a = 1, b = 0`, y `igual` se queda a 1 junto a `mayor`. El
diseño correcto pasa los 256 casos en los dos órdenes. Un latch es **memoria**, y la memoria solo se ve
probando **secuencias**, no solo valores.

## Mejora

**Un testbench que no dependa del orden.** Deja los bucles intercambiados en el testbench (es más
estricto) y comprueba que el diseño original sigue pasando.

Con el diseño original y los bucles intercambiados:

```bash
git checkout -- comparador4.vhd
```

```bash
ghdl -a --std=08 --workdir=build comparador4.vhd comparador4_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build comparador4_tb
```

```bash
ghdl -r --std=08 --workdir=build comparador4_tb --assert-level=error
```

**Resultado esperado:**

```text
comparador4_tb.vhd:48:5:@2570ns:(report note): comparador4: 256 casos OK
simulation finished @2570ns
```

Y la mejora de verdad es la del diseño: **valores por defecto al principio del proceso**. Con ellos, el
latch no puede aparecer aunque alguien añada otra rama mañana.

## Constrúyelo tú: tu propio codificador de prioridad

**Qué está pasando:** el comparador decidía con `if/elsif`. Un **codificador de prioridad** decide cuál
de varias peticiones gana: si llegan a la vez una interrupción del teclado y otra del reloj, el
controlador atiende primero la más importante. Tiene 4 entradas `r` (`r(3)` la más prioritaria), una
salida `idx` con el número de la que gana y `valido`, que dice si hay alguna. Lo construyes tú con
`process(all)`, valores por defecto e `if/elsif`, y pruebas también el `case?` de VHDL-2008, que deja
escribir `'-'` («no importa») en las opciones. Decides tú qué sale cuando no hay ninguna petición.

**Cómo se trabaja en cada paso:**

1. Lees para qué es el paso y qué hace el bloque.
2. Copias el bloque y lo pegas en el fichero, **debajo del comentario de ese paso** (`-- --- PASO N …`), en lugar de la línea `-- (pega aquí el bloque del paso N)`.
3. Guardas y vuelves a simular con los mismos comandos. La salida cambia paso a paso: cada vez fallan menos casos.

### 1 — Abrir el esqueleto y simularlo tal cual

**Para qué:** ver la especificación en marcha antes de escribir nada.

**Qué ocurre:** abres [`construye/M03-03-comparador-con-proceso/prioridad4.vhd`](../../construye/M03-03-comparador-con-proceso/prioridad4.vhd).
La entidad está completa y la arquitectura tiene un `process(all)` vacío con dos huecos dentro. El
testbench [`prioridad4_tb.vhd`](../../construye/M03-03-comparador-con-proceso/prioridad4_tb.vhd) prueba
las 16 combinaciones de `r` contra un modelo de referencia (recorre los bits y se queda con el `'1'` más
alto). Simulas sin tocar nada.

Desde la raíz del repositorio:

```bash
cd construye/M03-03-comparador-con-proceso
mkdir -p build
```

Analiza `prioridad4.vhd` y `prioridad4_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build prioridad4.vhd prioridad4_tb.vhd
```

Elabora `prioridad4_tb`:

```bash
ghdl -e --std=08 --workdir=build prioridad4_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build prioridad4_tb --assert-level=error --wave=build/wave.ghw
```

**Resultado esperado:**

```text
prioridad4_tb.vhd:40:7:@10ns:(assertion error): r=0000: se esperaba idx=00 valido=0, pero el circuito da idx=UU valido=U
ghdl:error: assertion failed
ghdl:error: simulation failed
exit=1
```

**Cómo se lee:** el proceso existe pero no asigna nada: salidas `U`. El primer caso, sin peticiones,
espera `idx=00` y `valido=0`.

### 2 — Valores por defecto

**Para qué:** dar valor a las dos salidas en todos los caminos antes de decidir nada: lo que sale si no
hay petición y la vacuna contra el latch.

**Qué ocurre:** pegas dos asignaciones al principio del proceso.

Pega debajo de `-- --- PASO 2`:

```vhdl
    -- Valores por defecto: lo que sale si ninguna rama dice otra cosa (r = "0000")
    idx    <= "00";
    valido <= '0';
```

**Resultado esperado** (el primer fallo se mueve al segundo caso):

```text
prioridad4_tb.vhd:40:7:@20ns:(assertion error): r=0001: se esperaba idx=00 valido=1, pero el circuito da idx=00 valido=0
ghdl:error: assertion failed
ghdl:error: simulation failed
exit=1
```

**Cómo se lee:** `r=0000` ya pasa (a 10 ns). Con `r=0001`, `idx=00` es correcto por casualidad, pero
`valido` debería ser 1.

### 3 — Quién gana: `if/elsif` del bit más alto al más bajo

**Para qué:** elegir la petición más alta. Aquí la prioridad de `if/elsif` (la primera condición que se
cumple gana) es justo lo que pide el circuito.

**Qué ocurre:** pegas un `if/elsif` debajo de los valores por defecto.

Pega debajo de `-- --- PASO 3`:

```vhdl
    -- if/elsif mira las condiciones EN ORDEN: la primera que se cumple gana.
    -- Aquí la prioridad es justo lo que queremos: r(3) se mira primero.
    if r(3) = '1' then
      idx <= "11"; valido <= '1';
    elsif r(2) = '1' then
      idx <= "10"; valido <= '1';
    elsif r(1) = '1' then
      idx <= "01"; valido <= '1';
    elsif r(0) = '1' then
      idx <= "00"; valido <= '1';
    end if;                       -- sin else: con r = "0000" se quedan los valores por defecto
```

**Resultado esperado:**

```text
prioridad4_tb.vhd:48:5:@170ns:(report note): prioridad4: 16 casos OK
simulation finished @170ns
exit=0
```

**Cómo se lee:** las 16 combinaciones en verde. Con `r = "0110"`, `r(3)` es 0 y `r(2)` es 1: gana la
segunda rama y las de abajo ni se miran. El `if` no tiene `else`, y no pasa nada: los valores por
defecto ya dan valor a las dos salidas cuando no hay ninguna petición. Para verlo en la placa, la carpeta
trae su `placa.yaml`: `scripts/placa.sh construye/M03-03-comparador-con-proceso` desde la raíz.

### 4 — Decide tú: ¿y sin valores por defecto?

**Para qué:** comprobar qué pasa con el `if` sin `else` cuando faltan los valores por defecto.

**Qué ocurre:** predice qué dirán la simulación y la síntesis. Borra las dos asignaciones del paso 2,
simula y después sintetiza.

Simula y sintetiza tu versión sin valores por defecto:

```bash
ghdl -a --std=08 --workdir=build prioridad4.vhd prioridad4_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build prioridad4_tb
```

```bash
ghdl -r --std=08 --workdir=build prioridad4_tb --assert-level=error
```

```bash
ghdl --synth --std=08 --workdir=build --out=verilog prioridad4 > build/prioridad4.v
```

**Resultado esperado:**

```text
prioridad4_tb.vhd:40:7:@10ns:(assertion error): r=0000: se esperaba idx=00 valido=0, pero el circuito da idx=UU valido=U
ghdl:error: assertion failed
ghdl:error: simulation failed
prioridad4.vhd:25:3:error: latch infered for net "idx" (use --latches)
  codificar: process(all)
  ^
prioridad4.vhd:25:3:error: latch infered for net "valido" (use --latches)
  codificar: process(all)
  ^
```

**Cómo se lee:** con `r = "0000"` no se cumple ninguna condición y nadie asigna `idx` ni `valido`: en
simulación siguen en `U` (nunca recibieron valor); en síntesis, tendrían que recordar la última petición:
un latch en cada salida. Vuelve a poner los valores por defecto.

### 5 — Decide tú: ¿y con `case?`?

**Para qué:** probar la forma de «tabla con comodines» de VHDL-2008 y ver qué entiende de ella la síntesis.

**Qué ocurre:** sustituye el `if/elsif` del paso 3 por este `case?`, en el que `'-'` significa «no importa».
Predice: ¿pasa el testbench? ¿Sale el mismo circuito? Simula y sintetiza con los comandos del paso 4.

```vhdl
    -- case? compara con '-' = «no importa»: "1---" vale para cualquier r con r(3) = '1'
    case? r is
      when "1---" => idx <= "11"; valido <= '1';   -- r(3) gana a todas
      when "01--" => idx <= "10"; valido <= '1';
      when "001-" => idx <= "01"; valido <= '1';
      when "0001" => idx <= "00"; valido <= '1';
      when others => null;                         -- "0000": se quedan los valores por defecto
    end case?;
```

**Resultado esperado:**

```text
prioridad4_tb.vhd:48:5:@170ns:(report note): prioridad4: 16 casos OK
simulation finished @170ns
prioridad4.vhd:35:7:warning: choice with meta-value is ignored
      when "1---" => idx <= "11"; valido <= '1';   -- r(3) gana a todas
      ^
prioridad4.vhd:36:7:warning: choice with meta-value is ignored
      when "01--" => idx <= "10"; valido <= '1';
      ^
prioridad4.vhd:37:7:warning: choice with meta-value is ignored
      when "001-" => idx <= "01"; valido <= '1';
      ^
```

**Cómo se lee:** la **simulación** entiende `case?`: los 16 casos pasan. La **síntesis** de GHDL 4.1 no:
avisa `choice with meta-value is ignored` en las tres filas con `'-'` y las descarta, así que el circuito
que fabricaría solo reconoce `r = "0001"`. Simular no es sintetizar: un aviso de `ghdl --synth` nunca se
ignora. Vuelve a poner el `if/elsif` del paso 3.

## Reto

### 1 — Arreglar el latch sin valores por defecto

**La situación:** un compañero dice que los valores por defecto «ensucian» el proceso y que prefiere que
cada rama asigne las tres salidas. Tu misión: partir de la versión rota del paso 6 (la que olvida `igual`
en el `elsif`), arreglarla **sin** valores por defecto y demostrar que ya no hay latch, con un testbench
que sí lo detectaría.

**Qué haces:**

1. Pon en `comparador4.vhd` el cuerpo del proceso del paso 6.
2. Pon en `comparador4_tb.vhd` los bucles intercambiados del apartado Investiga (`b` por fuera).
3. Corrige la rama que falla y comprueba simulación y síntesis.

**Pistas:** cuenta, rama por rama, cuántas salidas reciben valor: tienen que ser las tres en las tres.

**Lo que buscas:** `comparador4: 256 casos OK` con los bucles intercambiados y `ghdl --synth` sin el error
de latch (código 0).

<details>
<summary>Ver solución</summary>

```vhdl
    if a = b then
      igual <= '1';
      mayor <= '0';
      menor <= '0';
    elsif a > b then
      igual <= '0';               -- ahora las tres salidas en las tres ramas
      mayor <= '1';
      menor <= '0';
    else
      igual <= '0';
      mayor <= '0';
      menor <= '1';
    end if;
```

Simula y sintetiza:

```bash
ghdl -a --std=08 --workdir=build comparador4.vhd comparador4_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build comparador4_tb
```

```bash
ghdl -r --std=08 --workdir=build comparador4_tb --assert-level=error
echo $?
```

```bash
ghdl --synth --std=08 --workdir=build --out=verilog comparador4 > build/comparador4.v
echo synth=$?
```

```text
comparador4_tb.vhd:48:5:@2570ns:(report note): comparador4: 256 casos OK
simulation finished @2570ns
0
synth=0
```

Funciona, pero son nueve asignaciones donde con valores por defecto bastan seis, y la próxima rama que
alguien añada puede volver a olvidar una. **La regla:** en un proceso combinacional, toda salida recibe
valor en todos los caminos; la forma más segura es asignarlas todas al principio.

</details>

## Errores frecuentes

| Síntoma | Causa probable | Cómo arreglarlo |
|---------|----------------|-----------------|
| `error: latch infered for net "x" (use --latches)` | En algún camino del proceso, `x` no recibe valor | Valor por defecto al principio del proceso (o asignar en todas las ramas) |
| La placa dice `>> (no se pudo generar el esquema)` | El diseño tiene un latch y la síntesis lo rechaza | Arregla el latch; no añadas `--latches` para callar el aviso |
| El testbench pasa y en la placa dos salidas lucen a la vez | Latch que el orden de los casos del testbench no destapa | Prueba también otro orden (bucles intercambiados) |
| Un caso falla cuando solo cambia `b` | `process(a)`: lista de sensibilidad incompleta | `process(all)` |
| `NUMERIC_STD.">": metavalue detected, returning FALSE` en 0 ns | Las entradas valen `'U'` antes del primer caso | Valor inicial en las señales del testbench (`:= "0000"`) |
| `character '?' can only be used in strings or comments` | `case?` (VHDL-2008) analizado con otro estándar | `--std=08` en **todos** los comandos |
| `warning: choice with meta-value is ignored` en `ghdl --synth` | `case?` con `'-'`: la síntesis de GHDL 4.1 descarta esas filas | Usa `if/elsif` (o un `case` sin comodines) |

```bash
# Comprueba que no hay latch: sin mensajes y código 0
ghdl --synth --std=08 --workdir=build --out=verilog comparador4 > build/comparador4.v
echo $?
```

## Conclusiones

### Qué es un proceso combinacional

Una **descripción** de lógica, no un programa: el simulador la reevalúa cada vez que cambia una señal que
lee (`process(all)`), y dentro de ella cada señal se queda con la **última** asignación. La síntesis la
convierte en comparadores y multiplexores (`$eq`, `$gt`, 5 `$mux` en el comparador).

```text
process(all)                       hardware
  valores por defecto      →       cada salida tiene un valor base
  if a = b / elsif a > b   →       $eq, $gt y $mux que eligen '0' o '1'
  (falta una salida en una rama) → $dlatch: memoria que no querías
```

### Cómo debe ser

| Requisito | En el lab |
|-----------|-----------|
| `process(all)`, nunca una lista a mano | `process(a)` falla en simulación y sintetiza otra cosa distinta de lo simulado |
| Todas las salidas con valor en todos los caminos | Valores por defecto al principio |
| Probado de forma exhaustiva **y** en un orden que destape memoria | 256 casos; con los bucles intercambiados se ve el latch |
| Sin avisos de síntesis | `ghdl --synth` termina con 0 y sin `latch infered` |

### Dónde se rompe y cómo lo has detectado

| Fallo | Cómo lo has visto | Qué provoca |
|-------|-------------------|-------------|
| Una salida sin asignar en una rama | `latch infered for net "igual"`; en la placa, `igual` y `mayor` a la vez con `a=6, b=5` | Un latch: la salida depende del pasado |
| El testbench en un orden que no lo destapa | 256 casos OK con el latch dentro | Falsa confianza |
| Lista de sensibilidad incompleta | `a=0 b=1: … da igual=1` en simulación; la síntesis no avisa | Simulación y circuito no coinciden |
| `if` sin `else` y sin valores por defecto | `idx=UU valido=U` con `r=0000` | Otro latch |
| `case?` con comodines | `choice with meta-value is ignored` en la síntesis | El circuito sintetizado no es el simulado |

### Cómo se perfecciona

Plantilla fija para todo proceso combinacional: `process(all)`, valores por defecto de **todas** las
salidas, y después `if` o `case`. Revisar siempre la salida de `ghdl --synth`: el `latch infered` es el
aviso más fiable (más que el esquema de Yosys, que en este flujo no dibuja el latch). Y en el testbench,
además de cubrir todos los valores, recorrerlos en un orden que pase de un resultado a otro.

### En una frase

> 🔑 En un proceso combinacional, una salida sin valor en algún camino se convierte en memoria: valores
> por defecto al principio y `process(all)`, siempre.
