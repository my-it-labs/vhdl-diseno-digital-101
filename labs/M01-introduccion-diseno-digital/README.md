# M01 — Introducción al diseño digital

[← Página anterior](../../README.md) · [Siguiente página →](00-sistemas-digitales.md)

Antes del lenguaje, el circuito. Este módulo cubre el diseño digital que hay debajo de todo VHDL:
qué es un [sistema digital](../glosario/01-diseno-digital.md#sistema-digital), el [álgebra de Boole](../glosario/01-diseno-digital.md#algebra-de-boole), las [puertas lógicas](../glosario/01-diseno-digital.md#puerta-logica) y sus [tablas de verdad](../glosario/01-diseno-digital.md#tabla-de-verdad), la
simplificación de funciones y la diferencia entre [circuitos combinacionales](../glosario/01-diseno-digital.md#combinacional-secuencial) y secuenciales. Y desde el
primer lab, la herramienta con la que se trabaja todo el curso: simular un circuito sin placa, con [GHDL](../glosario/01-diseno-digital.md#ghdl),
un [testbench](../glosario/01-diseno-digital.md#testbench) que hace de especificación, las ondas en [Surfer](../glosario/01-diseno-digital.md#surfer) y la [placa virtual](../glosario/01-diseno-digital.md#placa-virtual).

## Qué aprenderás

- Simular un diseño con GHDL en sus [tres fases](../glosario/01-diseno-digital.md#flujo-ghdl) (analizar, elaborar, ejecutar) y saber qué deja cada una.
- Leer un testbench como la especificación del circuito y fiarte de su [código de salida](../glosario/06-simulacion.md#assert-level), no de un mensaje.
- Reconocer por su mensaje real los fallos del flujo: unidad [obsoleta](../glosario/01-diseno-digital.md#unidad-obsoleta), orden de análisis, `assert` que no para.
- Escribir las siete puertas lógicas en VHDL y comprobarlas con su tabla de verdad completa.
- Ver qué celdas salen de tu VHDL con `ghdl --synth` y [Yosys](../glosario/01-diseno-digital.md#yosys).
- Simplificar una función con un [mapa de Karnaugh](../glosario/01-diseno-digital.md#mapa-de-karnaugh) y demostrar con un [testbench exhaustivo](../glosario/01-diseno-digital.md#barrido-exhaustivo) que es la misma.
- Manejar tus diseños en la placa virtual: interruptores, LEDs y osciloscopio.

## Teoría

Los conceptos del módulo (sistema digital, bits y [buses](../glosario/01-diseno-digital.md#bit-y-bus), álgebra de Boole y sus leyes, tabla de puertas
con su operador VHDL, mapa de Karnaugh, combinacional frente a secuencial, [LUTs](../glosario/01-diseno-digital.md#lut) y [flip-flops](../glosario/04-secuencial.md#flip-flop-d)) están en
[00 — Sistemas digitales y álgebra de Boole](00-sistemas-digitales.md). Aquí, lo justo para cada lab.

> [!IMPORTANT]
> VHDL describe hardware, no un programa. `y <= a and b;` no se ejecuta una vez: es un cable conectado
> para siempre a la salida de una puerta AND.

### Bloque 1 — Simular un circuito sin placa

En este curso no hay FPGA: todo se **simula**. GHDL lo hace en tres fases: **analizar** cada fichero
(`ghdl -a`, guarda sus unidades en la [librería](../glosario/01-diseno-digital.md#libreria-work) `work`), **elaborar** el circuito completo a partir del
testbench (`ghdl -e`) y **ejecutarlo** (`ghdl -r`). El testbench mueve las entradas y comprueba las salidas
con `assert`. El tiempo es **simulado**: solo avanza cuando el testbench hace `wait`.

| Fase | Comando | Qué deja |
|------|---------|----------|
| Analizar | `ghdl -a` | `build/work-obj08.cf`, el catálogo de la librería `work` |
| Elaborar | `ghdl -e` | El circuito conectado, listo para simular |
| Ejecutar | `ghdl -r` | Los mensajes del testbench, el código de salida y, con `--wave`, las ondas |

**Demo: el tiempo simulado avanza a saltos.** Se demuestra que la simulación no es un reloj que corre,
sino una sucesión de instantes que decide el testbench. El lab trabaja el flujo completo, las ondas, las
trampas y la placa.

Qué vamos a ver: la puerta AND del lab simulada solo hasta los 25 ns, y la lista de instantes por los que pasa.

Entra en `ejercicios/M01-01-simular-sin-placa` y crea la carpeta de trabajo `build/`:

```bash
cd ejercicios/M01-01-simular-sin-placa
mkdir -p build
```

Analiza `puerta_and.vhd` y `puerta_and_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build puerta_and.vhd puerta_and_tb.vhd
```

Elabora `puerta_and_tb`:

```bash
ghdl -e --std=08 --workdir=build puerta_and_tb
```

Simula hasta 25 ns:

```bash
ghdl -r --std=08 --workdir=build puerta_and_tb --stop-time=25ns
```

Lo mismo, escribiendo cada instante por el que pasa la simulación:

```bash
ghdl -r --std=08 --workdir=build puerta_and_tb --stop-time=25ns --disp-time
```

[Ficha de `ghdl -r`](../comandos-lab.md#ghdl-r)

Resultado:

```text
ghdl:info: simulation stopped by --stop-time @20ns
```

```text
Now is 0ms +0
Now is 0ms +1
Now is 10ns +0
Now is 10ns +1
Now is 10ns +2
Now is 20ns +0
Now is 20ns +1
ghdl:info: simulation stopped by --stop-time @20ns
```

Cómo se lee:

| Línea | Qué significa |
|-------|---------------|
| `Now is 10ns +0`, `+1`, `+2` | En el instante 10 ns hay varios pasos (*[delta](../glosario/06-simulacion.md#ciclo-delta)*): en `+0` el testbench despierta, comprueba el caso anterior y pone las entradas nuevas; en `+1` cambian `a` y `b`; en `+2`, las salidas de las puertas |
| Solo `+0` y `+1` a los 20 ns | De `a=0 b=1` a `a=1 b=0`, `y` y `z` no cambian (0 y 1): no hace falta un tercer paso |
| Ningún `Now is 5ns` | Entre 0 y 10 ns no pasa nada: el simulador salta de un `wait` al siguiente |
| `stopped … @20ns` | Pedíamos 25 ns, pero el último instante con algo que hacer antes era 20 ns |
| Sin «4 casos OK» | El testbench no ha llegado al final: no ha comprobado los cuatro casos |

Qué señalar en pantalla: los saltos de 10 ns son el `constant T` del testbench; nadie ha mirado las salidas.

La pregunta que abre el lab: si el tiempo lo decide el testbench y nadie mira las ondas, **¿qué te dice que
la AND está bien, y qué pasa si el testbench detecta un fallo pero GHDL termina igual?**

**Ahora tú: [M01-01 — Simular un circuito sin placa](01-lab-simular-sin-placa.md).** Compruebas el entorno,
lees el testbench como especificación, simulas con los comandos explícitos, lees la tabla de verdad en
Surfer, rompes el diseño y el flujo de tres formas y manejas la puerta en la placa virtual.

### Bloque 2 — Puertas y tablas de verdad

Cada puerta lógica es un **operador** de VHDL (`and`, `or`, `not`, `nand`, `nor`, `xor`, `xnor`) y su
comportamiento completo es su **tabla de verdad**: con dos entradas, cuatro filas.

| Puerta | En VHDL | Vale 1 cuando… |
|--------|---------|----------------|
| AND | `a and b` | las dos valen 1 |
| OR | `a or b` | alguna vale 1 |
| NOT | `not a` | `a` vale 0 |
| XOR | `a xor b` | son distintas |

> [!WARNING]
> En VHDL `and` y `or` tienen la misma prioridad: mezclarlos sin paréntesis es un error de análisis.

**Demo: cada operador es una puerta del circuito.** Se demuestra que la [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) convierte cada operador
de VHDL en una puerta. El lab lo hace con otras puertas, dibuja el esquema y las prueba con su tabla.

Qué vamos a ver: la netlist que sale de la puerta AND y XOR del lab 01 (con el diseño analizado como en el bloque 1).

```bash
# En ejercicios/M01-01-simular-sin-placa, con build/ ya analizado
ghdl --synth --std=08 --workdir=build --out=verilog puerta_and | grep assign
```

[Ficha de `ghdl --synth`](../comandos-lab.md#ghdl-synth)

Resultado:

```text
  assign y = n2_o;
  assign z = n3_o;
  assign n2_o = a & b;
  assign n3_o = a ^ b;
```

Cómo se lee:

| Línea | De dónde sale |
|-------|---------------|
| `assign n2_o = a & b;` | `y <= a and b;`: una puerta AND |
| `assign n3_o = a ^ b;` | `z <= a xor b;`: una puerta XOR |
| `assign y = n2_o;` | El cable de la puerta llega a la patilla `y` |

Qué señalar en pantalla: dos líneas de VHDL, dos puertas; los cables intermedios (`n2_o`) los nombra la herramienta.

La pregunta que abre el lab: si cada operador es una puerta con una tabla de cuatro filas, **¿cuántas
filas tiene que probar un testbench para estar seguro de que la puerta es la que dice, y qué pasa si una
NOT niega la entrada equivocada?**

**Ahora tú: [M01-02 — Puertas y tablas de verdad](02-lab-puertas-y-tablas-de-verdad.md).** Recorres la tabla
de AND, OR y NOT con un testbench, ves sus celdas en Yosys, rompes una puerta y la precedencia, y escribes
tú NAND, NOR, XOR y XNOR.

### Bloque 3 — Simplificar funciones

Una función lógica se puede escribir de muchas formas con la misma tabla de verdad. La **canónica** tiene
un término por fila a 1; la **simplificada** agrupa unos vecinos con un **mapa de Karnaugh** y las leyes del
álgebra de Boole. Dos expresiones son el mismo circuito si coinciden en todas las filas.

| Ley | Ejemplo |
|-----|---------|
| Combinar | `ab'c + abc = ac` |
| Absorción | `a + ab = a` |
| [De Morgan](../glosario/01-diseno-digital.md#de-morgan) | `(ab)' = a' + b'` |

**Demo: una ley del álgebra, comprobada en todas las filas.** Se demuestra De Morgan con un testbench
mínimo que recorre los cuatro casos y compara las dos expresiones. El lab aplica la misma idea a una
función simplificada por Karnaugh, cuenta sus celdas y la rompe.

Qué vamos a ver: `not (a and b)` frente a `(not a) or (not b)`, en un fichero de prueba fuera del repositorio.

Crea una carpeta de prueba fuera del repositorio y entra en ella:

```bash
mkdir -p /tmp/demo && cd /tmp/demo
```

Crea el fichero `demorgan_tb.vhd`; `code` lo abre vacío en el editor:

```bash
code demorgan_tb.vhd
```

Pega este testbench y guarda (`Ctrl+S`). Recorre los cuatro valores de `a` y `b` y compara las dos
expresiones con un `assert`:

```vhdl
-- De Morgan: not (a and b) = (not a) or (not b), probado en los 4 casos
library ieee;
use ieee.std_logic_1164.all;

entity demorgan_tb is
end entity demorgan_tb;

architecture sim of demorgan_tb is
  constant BITS : std_logic_vector(0 to 1) := "01";   -- los dos valores de un bit
begin
  process
    variable izq, der : std_logic;
  begin
    for i in BITS'range loop
      for j in BITS'range loop
        izq := not (BITS(i) and BITS(j));
        der := (not BITS(i)) or (not BITS(j));
        report "a=" & to_string(BITS(i)) & " b=" & to_string(BITS(j))
             & "  not(a and b)=" & to_string(izq) & "  not a or not b=" & to_string(der);
        assert izq = der report "no son iguales" severity error;
      end loop;
    end loop;
    std.env.finish;
  end process;
end architecture sim;
```

Crea la carpeta de trabajo de GHDL:

```bash
mkdir -p build
```

Analiza el testbench (sin salida si no hay errores):

```bash
ghdl -a --std=08 --workdir=build demorgan_tb.vhd
```

Elabóralo:

```bash
ghdl -e --std=08 --workdir=build demorgan_tb
```

Simula y mira el código de salida:

```bash
ghdl -r --std=08 --workdir=build demorgan_tb --assert-level=error
echo $?
```

Resultado:

```text
demorgan_tb.vhd:18:9:@0ms:(report note): a=0 b=0  not(a and b)=1  not a or not b=1
demorgan_tb.vhd:18:9:@0ms:(report note): a=0 b=1  not(a and b)=1  not a or not b=1
demorgan_tb.vhd:18:9:@0ms:(report note): a=1 b=0  not(a and b)=1  not a or not b=1
demorgan_tb.vhd:18:9:@0ms:(report note): a=1 b=1  not(a and b)=0  not a or not b=0
simulation finished @0ms
0
```

Cómo se lee:

| Parte | Qué significa |
|-------|---------------|
| Cuatro líneas, una por combinación | La prueba es exhaustiva: no queda ningún caso |
| Las dos columnas iguales en cada línea | Las dos expresiones tienen la misma tabla: son la misma función |
| `@0ms` en todas | No hay `wait` ni circuito: es una comprobación del álgebra con variables, el tiempo no avanza |
| `0` | Ningún `assert` ha fallado |

Qué señalar en pantalla: la ley no se «cree», se prueba en sus cuatro filas.

La pregunta que abre el lab: con una ley de dos variables bastan cuatro filas; **cuando simplificas a mano
una función de tres o cuatro variables con un mapa de Karnaugh, ¿cómo sabes que no te has dejado un grupo,
y se nota en el circuito que sale?**

**Ahora tú: [M01-03 — Simplificar funciones](03-lab-simplificar-funciones.md).** Compruebas con un
testbench exhaustivo que la [forma canónica](../glosario/01-diseno-digital.md#forma-canonica) y la simplificada de la función mayoría son la misma, cuentas
sus celdas, rompes un grupo del mapa y simplificas tú una función de 4 variables.

## Páginas

<!-- gen:paginas -->
| # | Página | Qué hay |
|---|--------|---------|
| 00 | [Sistemas digitales y álgebra de Boole](00-sistemas-digitales.md) | Señal digital, bits y buses, álgebra de Boole, puertas, combinacional frente a secuencial |
| 01 | [Lab — Simular un circuito sin placa](01-lab-simular-sin-placa.md) | Abres el entorno, simulas una puerta AND con GHDL, ves sus ondas en Surfer y la manejas en la placa virtual |
| 02 | [Lab — Puertas y tablas de verdad](02-lab-puertas-y-tablas-de-verdad.md) | Recorres la tabla de verdad de AND, OR y NOT con un testbench, ves su esquema con Yosys y escribes tú NAND, NOR, XOR y XNOR |
| 03 | [Lab — Simplificar funciones](03-lab-simplificar-funciones.md) | Compruebas con un testbench exhaustivo que la forma canónica y la simplificada de la función mayoría son el mismo circuito, y simplificas tú una de 4 variables |

→ Empieza por **[00 — Sistemas digitales y álgebra de Boole](00-sistemas-digitales.md)**.
<!-- /gen:paginas -->

## Conclusiones del módulo

### Qué te llevas

| Concepto | Qué es | Dónde lo has visto |
|----------|--------|--------------------|
| Simulación | Analizar, elaborar y ejecutar un diseño contra su testbench | M01-01: `ghdl -a`, `-e`, `-r` |
| Testbench | La especificación: mueve entradas y comprueba salidas con `assert` | Los tres labs |
| Tabla de verdad | El comportamiento completo de una función combinacional | M01-02: 4 filas por puerta |
| Operador lógico | Una puerta: `and`, `or`, `not`, `nand`, `nor`, `xor`, `xnor` | M01-02 y `puertas2` |
| Karnaugh | Agrupar unos vecinos para quitar variables | M01-03: `ab + ac + bc`, `b'd' + bd` |
| [Equivalencia](../glosario/01-diseno-digital.md#equivalencia) | Dos expresiones con la misma tabla son el mismo circuito | M01-03: testbench exhaustivo |
| Esquema | El circuito que sale del VHDL (`ghdl --synth` + Yosys) | M01-02 (3 celdas), M01-03 (13 frente a 5) |

### Dónde se rompe

| Fallo | Cómo avisa |
|-------|------------|
| Simular sin `--assert-level=error` | Errores en pantalla, pero «casos OK» y `0` |
| Reanalizar solo el diseño | `is obsoleted by entity` |
| Analizar el testbench primero | `unit "…" not found in library "work"` |
| `and` y `or` sin paréntesis | `only one type of logical operators may be used to combine relation` |
| Una puerta o un grupo equivocado | Un `assert` en la fila exacta, con esperado y obtenido |

### En una frase

> 🔑 Un circuito combinacional es su tabla de verdad: VHDL la describe con operadores, la síntesis la
> convierte en puertas y el testbench, probándola entera, es lo que garantiza que el circuito la cumple.
