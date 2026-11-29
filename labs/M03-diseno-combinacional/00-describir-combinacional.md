# Describir lógica combinacional

[← Página anterior](README.md) · [Siguiente página →](01-lab-multiplexor.md)

Un circuito **combinacional** es aquel cuyas salidas dependen **solo** de las entradas de ahora: no
recuerda nada. [Multiplexores](../glosario/03-combinacional.md#multiplexor), [decodificadores](../glosario/03-combinacional.md#decodificador), [comparadores](../glosario/03-combinacional.md#comparador), sumadores y [ALU](../glosario/03-combinacional.md#alu) son combinacionales. En VHDL
se describen con operadores, con [asignaciones concurrentes](../glosario/02-lenguaje-vhdl.md#asignacion-concurrente) y con [procesos combinacionales](../glosario/03-combinacional.md#proceso-combinacional). Esta página
reúne las tres herramientas y la regla que separa un [circuito combinacional](../glosario/01-diseno-digital.md#combinacional-secuencial) de uno que, sin querer,
tiene memoria.

> [!IMPORTANT]
> **VHDL describe hardware, no un programa.** Cada asignación y cada proceso es un trozo de circuito que
> está funcionando siempre y a la vez que los demás. El orden en que se escriben las sentencias
> concurrentes en la arquitectura no importa.

## Operadores

### Lógicos

| Operador | Qué hace | Ejemplo con bits | Ejemplo con vectores |
|----------|----------|------------------|----------------------|
| `not` | Invierte | `not '1'` = `'0'` | `not "0011"` = `"1100"` |
| `and`, `or` | Y, O | `'1' and '0'` = `'0'` | `"0110" and "0011"` = `"0010"` |
| `nand`, `nor` | Y, O negadas | `'1' nand '1'` = `'0'` | `"0110" nor "0011"` = `"1000"` |
| `xor`, `xnor` | O exclusiva, y su negación | `'1' xor '1'` = `'0'` | `"0110" xor "0011"` = `"0101"` |

Con vectores, el operador se aplica **bit a bit** (los dos vectores han de tener el mismo ancho).

**`and`, `or`, `xor`… no tienen precedencia entre sí.** En otros lenguajes `a and b or c` se lee como
`(a and b) or c`; en VHDL es un error:

```vhdl
  y <= a and b or c;            -- ¿(a and b) or c, o a and (b or c)?
```

```text
prec.vhd:8:16:error: only one type of logical operators may be used to combine relation
  y <= a and b or c;
               ^
```

Hay que poner paréntesis: `y <= (a and b) or c;`. Mezclar el mismo operador sí se puede:
`a and b and c`. `not` es la excepción: se aplica primero (`not a and b` es `(not a) and b`).

### Relacionales

| Operador | Significado | Devuelve |
|----------|-------------|----------|
| `=` | igual | `boolean` (`true`/`false`), no `'1'`/`'0'` |
| `/=` | distinto (no `!=`) | `boolean` |
| `<`, `<=`, `>`, `>=` | menor, menor o igual, mayor, mayor o igual | `boolean` |

> [!WARNING]
> `<=` significa dos cosas según **dónde** esté. Al principio de una sentencia, `y <= …` es **asignación
> a una señal**. Dentro de una condición, `a <= b` es **menor o igual**. En `y <= '1' when a <= b else '0';`
> aparecen las dos: la primera asigna, la segunda compara. `:=` es otra cosa: asignación a una [variable](../glosario/03-combinacional.md#variable)
> o valor inicial.

Como devuelven `boolean`, no se puede escribir `igual <= (a = b);` si `igual` es `std_logic`. Se usa una
[asignación condicional](../glosario/03-combinacional.md#asignacion-condicional): `igual <= '1' when a = b else '0';`.

### Aritméticos (con `numeric_std`)

Un `std_logic_vector` son solo bits: no es un número y no se puede sumar. Para hacer aritmética se usa la
[librería](../glosario/01-diseno-digital.md#libreria-work) `ieee.numeric_std` y sus tipos:

| Tipo | Qué es | `"1111"` vale |
|------|--------|---------------|
| `unsigned` | Número [sin signo](../glosario/02-lenguaje-vhdl.md#unsigned-signed) | 15 |
| `signed` | Número con signo (complemento a 2) | -1 |

```vhdl
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;       -- unsigned, signed, resize, to_integer, to_unsigned…

  signal a, b : unsigned(3 downto 0);
  signal y    : unsigned(4 downto 0);
  ...
  y <= resize(a, 5) + resize(b, 5);       -- ampliar ANTES de sumar
```

El resultado de `a + b` tiene el ancho del operando más ancho: dos `unsigned` de 4 bits dan 4 bits, y el
acarreo se pierde. Si se asigna a una señal de 5 bits sin `resize`, compila, pero la simulación se para:

```vhdl
  y <= a + b;                   -- 4 bits en una señal de 5
```

```text
ghdl:error: bound check failure at ancho.vhd:9
ghdl:error: simulation failed
```

Y `resize(a + b, 5)` compila y simula, pero `15 + 1` da `0`: el acarreo se perdió **dentro** de la suma.
Por eso `resize` va en cada operando, antes de operar. Las [conversiones](../glosario/02-lenguaje-vhdl.md#tipado-fuerte) más usadas:

| Quiero… | Escribo |
|---------|---------|
| Leer un `std_logic_vector` como número | `unsigned(d)` |
| Un número VHDL (`integer`) a partir de un `unsigned` | `to_integer(unsigned(d))` |
| Un `unsigned` de 4 bits a partir de un entero | `to_unsigned(9, 4)` |
| Volver a `std_logic_vector` | `std_logic_vector(u)` |

### Concatenación

`&` pega bits o vectores, el primero a la izquierda (el más significativo):

```vhdl
  palabra <= cout & s;          -- 1 bit + 3 bits = vector de 4 bits
  y       <= '0' & a;           -- otra forma de ampliar a 5 bits un unsigned de 4
```

## Asignaciones concurrentes

Una asignación concurrente vive en la arquitectura, después de `begin`, fuera de cualquier proceso. Es un
cable **siempre activo**: cuando cambia algo de lo que lee, se recalcula.

| Forma | Sintaxis | Para qué | Hardware |
|-------|----------|----------|----------|
| Simple | `y <= a and b;` | Una expresión | Puertas |
| Condicional | `y <= a when c1 else b when c2 else d;` | Decidir con condiciones, **en orden** (el «ternario» de VHDL) | Cadena de multiplexores 2 a 1, con prioridad |
| Selectiva | `with sel select y <= a when "00", b when "01", d when others;` | Una tabla: un valor por cada valor de `sel` | Un multiplexor de N entradas |

```vhdl
  -- Condicional: la primera condición que se cumple gana; el último else cubre todo lo demás
  y <= "11" when r(3) = '1' else
       "10" when r(2) = '1' else
       "00";

  -- Selectiva: todas las opciones al mismo nivel; others cubre lo que no se ha escrito
  with d select seg <=
    "0000001" when "0000",
    "1001111" when "0001",
    "1111111" when others;
```

**`others` es obligatorio** en un `with … select` sobre `std_logic_vector`: cada bit tiene [9 valores](../glosario/02-lenguaje-vhdl.md#std-logic)
posibles (`'U'`, `'X'`, `'0'`, `'1'`, `'Z'`, `'W'`, `'L'`, `'H'`, `'-'`), así que dos bits no son 4
combinaciones, son 81. Sin `others`, [GHDL](../glosario/01-diseno-digital.md#ghdl) dice `missing choice(s)`. **El último `else`** de una
condicional no es obligatorio para el compilador, pero sin él, si ninguna condición se cumple, la señal
conserva su valor: eso ya no es combinacional (ver «La regla de oro»).

## Procesos combinacionales

Cuando la lógica tiene decisiones anidadas, un **proceso** es más cómodo. Por fuera, un proceso es **una
sentencia concurrente más**; por dentro, sus sentencias se leen de arriba abajo.

```vhdl
  comparar: process(all)        -- all: se reevalúa cuando cambia cualquier señal que lee
  begin
    igual <= '0';               -- valores por defecto
    mayor <= '0';
    menor <= '0';
    if a = b then
      igual <= '1';
    elsif a > b then
      mayor <= '1';
    else
      menor <= '1';
    end if;
  end process comparar;
```

| Idea | Qué significa |
|------|---------------|
| **Un process no es un programa** | No se ejecuta una vez: el simulador lo **reevalúa en cada evento** de una señal de su lista. Describe un circuito que siempre está calculando |
| **`process(all)`** ([VHDL-2008](../glosario/02-lenguaje-vhdl.md#vhdl-2008)) | La [lista de sensibilidad](../glosario/03-combinacional.md#lista-de-sensibilidad) la calcula el compilador: todas las señales que el proceso lee. Con una lista a mano incompleta (`process(a)`), la simulación no se parece al circuito |
| **Una señal asignada dos veces: gana la última** | Las señales no cambian mientras el proceso se ejecuta; al terminar, cada una toma la última asignación. Por eso funcionan los [valores por defecto](../glosario/03-combinacional.md#valor-por-defecto) |
| **`if` / `elsif` / `else`** | Decisiones con prioridad, como `when … else` |
| **`case`** | Una tabla, como `with … select`. Tiene que cubrir **todas** las opciones (con `when others`). En VHDL-2008, `case?` admite `'-'` («no importa») |

### Variables frente a señales dentro de un proceso

| | Señal (`signal`, `<=`) | Variable (`variable`, `:=`) |
|--|------------------------|------------------------------|
| Dónde se declara | En la arquitectura (o es un puerto) | Dentro del proceso |
| Cuándo cambia | Al terminar el proceso (gana la última asignación) | **En el momento**, en la línea siguiente ya vale lo nuevo |
| Se ve fuera del proceso | Sí: es un cable | No |
| En [Surfer](../glosario/01-diseno-digital.md#surfer) | Sí | No |

```vhdl
  process(all)
    variable t : unsigned(4 downto 0);
  begin
    t := resize(a, 5) + resize(b, 5);   -- t ya vale la suma en la línea siguiente
    y <= t;                             -- y la recibe al terminar el proceso
  end process;
```

En lógica combinacional, una variable es un resultado intermedio con nombre. Si dudas, usa señales: es
lo que verás en las ondas.

## La regla de oro: sin latches

> [!IMPORTANT]
> En lógica combinacional, **toda salida recibe valor en todas las ramas**: en cada `if` y su `else`, en
> cada opción del `case`, o con un **valor por defecto** al principio del proceso. Si en algún camino
> una salida no recibe valor, tiene que recordar el que tenía, y aparece un **[latch](../glosario/03-combinacional.md#latch)**: un elemento de
> memoria que no querías.

```vhdl
  -- MAL: si a /= b, igual no recibe valor -> latch
  process(all)
  begin
    if a = b then
      igual <= '1';
    end if;
  end process;

  -- BIEN: valor por defecto, y después la excepción
  process(all)
  begin
    igual <= '0';
    if a = b then
      igual <= '1';
    end if;
  end process;
```

GHDL lo detecta al sintetizar: `error: latch infered for net "igual" (use --latches)`. La simulación
puede no notarlo: un latch solo se ve cuando una secuencia de entradas lo destapa. Lo trabajas en el
[lab del comparador](03-lab-comparador-con-proceso.md).

## Bloques combinacionales típicos

| Bloque | Qué hace | Forma natural en VHDL | Celda de [Yosys](../glosario/01-diseno-digital.md#yosys) | Lab |
|--------|----------|-----------------------|----------------|-----|
| Multiplexor | Elige una de N entradas según un selector | `with sel select` o `when … else` | `$pmux` o cadena de `$mux` | [Multiplexor](01-lab-multiplexor.md) |
| Decodificador | Traduce un código a otro (BCD → [7 segmentos](../glosario/03-combinacional.md#display-7-segmentos)) | `with d select` o una [ROM](../glosario/03-combinacional.md#rom-constante) constante | `$pmux` de constantes, o memoria | [Decodificador](02-lab-decodificador-7-segmentos.md) |
| Comparador | Dice si `a` es igual, mayor o menor que `b` | `process(all)` con `if`, o `when … else` | `$eq`, `$gt`, `$mux` | [Comparador](03-lab-comparador-con-proceso.md) |
| [Codificador de prioridad](../glosario/03-combinacional.md#codificador-de-prioridad) | Dice qué entrada activa es la más alta | `process(all)` con `if/elsif` | `$mux` | [Comparador](03-lab-comparador-con-proceso.md) |
| ALU | Calcula varias operaciones y elige una | [Señales internas](../glosario/02-lenguaje-vhdl.md#senal-interna) + `with op select` | `$add`, `$sub`, `$and`, `$xor`, `$pmux` | [Multiplexor](01-lab-multiplexor.md) |

Todos son, en el fondo, multiplexores y comparadores. Por eso en el esquema de Yosys aparecen tantas
celdas `$mux` y `$eq`: es la forma en que la [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) representa una decisión.
