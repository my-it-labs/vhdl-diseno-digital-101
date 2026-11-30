# Demo — Tipos de datos

[← Página anterior](02-lab-senales-internas.md) · [Siguiente página →](../M03-diseno-combinacional/README.md)

Esta demostración recorre los **tipos de datos** que se usan en un diseño VHDL con un ejemplo mínimo:
un [testbench](../glosario/01-diseno-digital.md#testbench), `ejercicios/M02-03-tipos-de-datos/tipos_tb.vhd`, que no prueba ningún circuito. Solo
declara una señal, una constante o una [variable](../glosario/03-combinacional.md#variable) de cada tipo y las imprime con `report`. Así se ve qué
valor tiene cada una y cómo se escribe, sin ondas ni circuito de por medio.

## Punto de partida

- Codespace del curso abierto, con la terminal en `/workspaces/vhdl-diseno-digital-101`.
- Carpeta: `ejercicios/M02-03-tipos-de-datos/`, con un único fichero,
  [`tipos_tb.vhd`](../../ejercicios/M02-03-tipos-de-datos/tipos_tb.vhd).
- No hay diseño ni placa: el testbench se analiza, se elabora y se ejecuta solo.

## Recorrido

### 1. Las dos librerías

El fichero empieza con las dos líneas `use` que aparecen en casi todos los diseños:

```vhdl
library ieee;
use ieee.std_logic_1164.all;    -- std_logic, std_logic_vector
use ieee.numeric_std.all;       -- unsigned, signed, to_integer, to_unsigned...
```

`std_logic_1164` trae el bit de cable (`std_logic`) y los vectores de bits. `numeric_std` trae los
vectores **con valor numérico** (`unsigned`, `signed`) y las funciones de [conversión](../glosario/02-lenguaje-vhdl.md#tipado-fuerte). Los tipos
`integer`, `natural`, `boolean` y `time` vienen de serie, sin `use`.

### 2. La ejecución completa

El testbench se analiza, se elabora y se ejecuta con los tres comandos de siempre. No lleva
`--assert-level=error` porque no tiene `assert`: solo imprime.

Entra en la carpeta y crea la carpeta de trabajo:

```bash
cd ejercicios/M02-03-tipos-de-datos
mkdir -p build
```

Analiza `tipos_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build tipos_tb.vhd
```

Elabora `tipos_tb`:

```bash
ghdl -e --std=08 --workdir=build tipos_tb
```

Simula:

```bash
ghdl -r --std=08 --workdir=build tipos_tb
echo $?
```

[`ghdl -a`](../comandos-lab.md#ghdl-a) · [`ghdl -e`](../comandos-lab.md#ghdl-e) · [`ghdl -r`](../comandos-lab.md#ghdl-r)

Todo ocurre en el instante `@1ns`: el proceso espera 1 ns al principio para que las señales tomen su
valor y después imprime sin volver a esperar. Las secciones siguientes van trozo a trozo por la salida.

### 3. `std_logic`: un bit de cable con 9 valores

```vhdl
    for v in std_ulogic loop    -- recorre el tipo entero, de 'U' a '-'
      report "valor " & std_ulogic'image(v);
    end loop;
```

```text
tipos_tb.vhd:59:5:@1ns:(report note): --- std_logic: 9 valores ---
tipos_tb.vhd:61:7:@1ns:(report note): valor 'U'
tipos_tb.vhd:61:7:@1ns:(report note): valor 'X'
tipos_tb.vhd:61:7:@1ns:(report note): valor '0'
tipos_tb.vhd:61:7:@1ns:(report note): valor '1'
tipos_tb.vhd:61:7:@1ns:(report note): valor 'Z'
tipos_tb.vhd:61:7:@1ns:(report note): valor 'W'
tipos_tb.vhd:61:7:@1ns:(report note): valor 'L'
tipos_tb.vhd:61:7:@1ns:(report note): valor 'H'
tipos_tb.vhd:61:7:@1ns:(report note): valor '-'
```

Un bit de cable no es solo 0 o 1. Los [nueve valores](../glosario/02-lenguaje-vhdl.md#std-logic), en el orden en que los define la [librería](../glosario/01-diseno-digital.md#libreria-work):

| Valor | Significado | Dónde se ve en el curso |
|-------|-------------|-------------------------|
| `'U'` | Sin inicializar: nadie le ha dado valor | Una salida que la [architecture](../glosario/02-lenguaje-vhdl.md#architecture) no escribe |
| `'X'` | Desconocido fuerte: conflicto | Dos sentencias que escriben `'0'` y `'1'` a la vez |
| `'0'`, `'1'` | Cero y uno fuertes | Lo normal |
| `'Z'` | Alta impedancia: la salida está suelta | [Buses](../glosario/01-diseno-digital.md#bit-y-bus) compartidos |
| `'W'`, `'L'`, `'H'` | Desconocido, cero y uno **débiles** (resistencias de pull) | Poco en diseño de FPGA |
| `'-'` | «No importa» | Tablas en las que una salida da igual |

Que haya nueve valores es lo que permite ver los errores: un `'U'` o una `'X'` en las ondas avisa de
algo que en un circuito real sería un 0 o un 1 al azar.

### 4. `'U'` por defecto y la resolución de dos escritores

En la zona de declaraciones de la architecture hay tres señales; fuera del proceso, dos de ellas
tienen **dos** sentencias que las escriben:

```vhdl
  signal sin_valor : std_logic;
  signal choque    : std_logic;   -- '0' y '1' a la vez      -> 'X'
  signal bus_z     : std_logic;   -- 'Z' (suelto) y '1'      -> '1'
  ...
  choque <= '0';                -- driver 1
  choque <= '1';                -- driver 2 (en un diseño real, un error)
  bus_z  <= 'Z';                -- driver 1: "no conduzco"
  bus_z  <= '1';                -- driver 2
```

```text
tipos_tb.vhd:63:5:@1ns:(report note): sin_valor = U   (nadie la ha escrito)
tipos_tb.vhd:64:5:@1ns:(report note): choque    = X   ('0' y '1' a la vez)
tipos_tb.vhd:65:5:@1ns:(report note): bus_z     = 1   ('Z' y '1': gana '1')
```

`sin_valor` no tiene valor inicial ni nadie la escribe: se queda en `'U'`. Cada sentencia que escribe
una señal es un **[driver](../glosario/02-lenguaje-vhdl.md#doble-driver)**; `std_logic` es un tipo **[resuelto](../glosario/02-lenguaje-vhdl.md#tipo-resuelto)**, que combina los drivers con una tabla:
`'0'` contra `'1'` da `'X'` (dos salidas en cortocircuito) y `'Z'` contra `'1'` da `'1'` (una salida
suelta no molesta). En un diseño, una señal con dos drivers es casi siempre un error; la [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) la
rechaza.

### 5. `std_logic_vector`: varios bits y su rango

```vhdl
    variable v8  : std_logic_vector(ANCHO - 1 downto 0) := x"A5";
```

```text
tipos_tb.vhd:68:5:@1ns:(report note): v8 = 10100101  hex A5  longitud 8  rango 7 downto 0
tipos_tb.vhd:71:5:@1ns:(report note): v8(7) = 1  v8(3 downto 0) = 0101
```

`std_logic_vector(7 downto 0)` es un bus de 8 bits numerados de 7 (a la izquierda, el de más peso) a 0.
`x"A5"` es un literal hexadecimal: cada cifra son 4 bits, `A` = `1010`, `5` = `0101`. `v8(7)` es un
bit suelto y `v8(3 downto 0)` un trozo del bus. Un `std_logic_vector` es solo un **montón de bits**:
no tiene valor numérico y no se puede sumar.

### 6. `unsigned` y `signed`: los mismos bits, otro número

```vhdl
    constant C4  : std_logic_vector(3 downto 0) := "1111";
    ...
         & "  unsigned -> " & integer'image(to_integer(unsigned(C4)))
         & "  signed -> "   & integer'image(to_integer(signed(C4)));
```

```text
tipos_tb.vhd:73:5:@1ns:(report note): --- unsigned / signed: los mismos bits, otro número ---
tipos_tb.vhd:74:5:@1ns:(report note): C4 = 1111  unsigned -> 15  signed -> -1
```

`unsigned` y `signed` (de `numeric_std`) son vectores de bits que **sí** son números, y con ellos se
suma y se compara. Los cuatro unos son 15 leídos [sin signo](../glosario/02-lenguaje-vhdl.md#unsigned-signed) y -1 leídos en complemento a 2. Los bits no
cambian; cambia quién los interpreta. Es lo mismo que elegir **Unsigned** o **Signed** en
[Surfer](../surfer.md#formato-bus).

### 7. `integer`, `natural` y `boolean`

```vhdl
  subtype digito_t is integer range 0 to 9;
  ...
    variable d   : digito_t := 7;
    variable n   : natural  := 0;
  ...
    report "(3 <= 5) = " & boolean'image(3 <= 5)
         & "   (3 /= 3) = " & boolean'image(3 /= 3);
```

```text
tipos_tb.vhd:78:5:@1ns:(report note): --- integer, natural, boolean ---
tipos_tb.vhd:79:5:@1ns:(report note): d (digito_t, 0 a 9) = 7  natural n = 0  integer'high = 2147483647
tipos_tb.vhd:82:5:@1ns:(report note): (3 <= 5) = true   (3 /= 3) = false
```

`integer` es un entero de 32 bits con signo (hasta 2 147 483 647). Con `range 0 to 9`, el simulador
vigila que nunca se salga, y la síntesis sabe que bastan 4 bits. `natural` es un `integer` de 0 en
adelante. `boolean` vale `true` o `false`: es lo que devuelve una comparación.

En la última línea, `3 <= 5` está **dentro de una expresión**, así que es «menor o igual» y no una
asignación. Y `/=` es «distinto de» (no `!=` como en otros lenguajes).

### 8. Tipo enumerado: los estados de una máquina

```vhdl
  type estado_t is (REPOSO, CONTANDO, FIN);
  ...
    variable e   : estado_t := REPOSO;
```

```text
tipos_tb.vhd:85:5:@1ns:(report note): --- tipo enumerado ---
tipos_tb.vhd:86:5:@1ns:(report note): e = reposo  posicion 0  siguiente contando  ultimo fin
```

Un [tipo enumerado](../glosario/05-maquinas-de-estados.md#tipo-enumerado) es una lista de nombres. Así se escriben los estados de una [máquina de estados](../glosario/05-maquinas-de-estados.md#maquina-de-estados):
se lee `REPOSO`, no «estado 0». Cada nombre tiene una posición (`'pos`), un siguiente (`'succ`) y el
tipo un último valor (`'high`). VHDL no distingue mayúsculas de minúsculas: `'image` los devuelve en
minúsculas. La síntesis decide cuántos bits hacen falta para codificarlos.

### 9. `array`: una ROM constante

```vhdl
  type rom_t is array (0 to 3) of std_logic_vector(6 downto 0);
  constant ROM_7SEG : rom_t := ("1111110", "0110000", "1101101", "1111001");
```

```text
tipos_tb.vhd:90:5:@1ns:(report note): --- array (ROM constante) ---
tipos_tb.vhd:92:7:@1ns:(report note): ROM_7SEG(0) = 1111110
tipos_tb.vhd:92:7:@1ns:(report note): ROM_7SEG(1) = 0110000
tipos_tb.vhd:92:7:@1ns:(report note): ROM_7SEG(2) = 1101101
tipos_tb.vhd:92:7:@1ns:(report note): ROM_7SEG(3) = 1111001
```

Un `array` es una tabla de tamaño fijo de elementos del mismo tipo. Declarada como `constant`, es una
**[ROM](../glosario/03-combinacional.md#rom-constante)**: aquí, los segmentos `abcdefg` que se encienden para los dígitos 0 a 3 de un [display](../glosario/03-combinacional.md#display-7-segmentos). Se indexa
con un número entre paréntesis.

### 10. `record`: campos con nombre

```vhdl
  type muestra_t is record
    canal : natural range 0 to 7;
    valor : unsigned(7 downto 0);
    valida : boolean;
  end record;
  ...
    m := (canal => 3, valor => x"2A", valida => true);
```

```text
tipos_tb.vhd:95:5:@1ns:(report note): --- record ---
tipos_tb.vhd:97:5:@1ns:(report note): m.canal = 3  m.valor = 42  m.valida = true
```

Un `record` agrupa campos de tipos distintos con nombre, como una estructura. Se accede con
`m.canal`. `x"2A"` en un `unsigned` es el número 42.

### 11. Conversiones

```vhdl
    report "to_integer(unsigned(""0110"")) = " & integer'image(to_integer(unsigned'("0110")));
    report "std_logic_vector(to_unsigned(5, 4)) = " & to_string(std_logic_vector(to_unsigned(5, 4)));
    report "std_logic_vector(to_signed(-3, 4))  = " & to_string(std_logic_vector(to_signed(-3, 4)));
    report "ROM_7SEG(to_integer(unsigned(""10""))) = "
         & to_string(ROM_7SEG(to_integer(unsigned'("10"))));
```

```text
tipos_tb.vhd:101:5:@1ns:(report note): --- conversiones ---
tipos_tb.vhd:102:5:@1ns:(report note): to_integer(unsigned("0110")) = 6
tipos_tb.vhd:103:5:@1ns:(report note): std_logic_vector(to_unsigned(5, 4)) = 0101
tipos_tb.vhd:104:5:@1ns:(report note): std_logic_vector(to_signed(-3, 4))  = 1101
tipos_tb.vhd:105:5:@1ns:(report note): ROM_7SEG(to_integer(unsigned("10"))) = 1101101
tipos_tb.vhd:108:5:@1ns:(report note): tipos_tb: recorrido terminado
simulation finished @1ns
0
```

VHDL no convierte tipos por su cuenta. Los caminos habituales:

```text
 std_logic_vector ──unsigned(…)──▶ unsigned ──to_integer(…)──▶ integer
 integer ──to_unsigned(n, bits)──▶ unsigned ──std_logic_vector(…)──▶ std_logic_vector
```

| Quiero… | Escribo |
|---------|---------|
| El número que hay en un `std_logic_vector` | `to_integer(unsigned(v))` (o `signed(v)` si tiene signo) |
| Un `std_logic_vector` de 4 bits con el 5 | `std_logic_vector(to_unsigned(5, 4))` |
| Usar un bus como índice de una tabla | `ROM_7SEG(to_integer(unsigned(dir)))` |

`unsigned(…)` solo cambia la etiqueta del tipo (los bits son los mismos); `to_integer` y `to_unsigned`
sí calculan. A `to_unsigned` hay que decirle cuántos bits quieres. El `0` final es el [código de salida](../glosario/06-simulacion.md#assert-level):
el recorrido termina bien.

### 12. Lo que pasa al olvidar `numeric_std`

Si la línea `use ieee.numeric_std.all;` se comenta y se vuelve a analizar el fichero:

```bash
# Analiza el testbench con la línea de numeric_std comentada
ghdl -a --std=08 --workdir=build tipos_tb.vhd
echo $?
```

```text
tipos_tb.vhd:36:13:error: no declaration for "unsigned"
    valor : unsigned(7 downto 0);
            ^
tipos_tb.vhd:75:45:error: no declaration for "to_integer"
         & "  unsigned -> " & integer'image(to_integer(unsigned(C4)))
                                            ^
tipos_tb.vhd:98:43:error: no declaration for "to_integer"
         & "  m.valor = " & integer'image(to_integer(m.valor))
                                          ^
tipos_tb.vhd:102:64:error: no declaration for "to_integer"
    report "to_integer(unsigned(""0110"")) = " & integer'image(to_integer(unsigned'("0110")));
                                                               ^
tipos_tb.vhd:103:82:error: no declaration for "to_unsigned"
    report "std_logic_vector(to_unsigned(5, 4)) = " & to_string(std_logic_vector(to_unsigned(5, 4)));
                                                                                 ^
tipos_tb.vhd:104:82:error: no declaration for "to_signed"
    report "std_logic_vector(to_signed(-3, 4))  = " & to_string(std_logic_vector(to_signed(-3, 4)));
                                                                                 ^
tipos_tb.vhd:106:31:error: no declaration for "to_integer"
         & to_string(ROM_7SEG(to_integer(unsigned'("10"))));
                              ^
1
```

«No declaration for» quiere decir que el nombre no existe donde se usa: `unsigned`, `to_integer` y
compañía viven en `numeric_std`, y sin el `use` no se ven. Cuando aparece este mensaje con un tipo o
una función que se sabe que existe, lo primero es revisar los `use` del principio.

### 13. Lo que pasa al salirse del rango

Si en la declaración de `d` se cambia el valor inicial de 7 a 10, [fuera del rango](../glosario/02-lenguaje-vhdl.md#entero-con-rango) `0 to 9`:

```bash
# Analiza el testbench con d := 10
ghdl -a --std=08 --workdir=build tipos_tb.vhd
echo $?
```

```text
tipos_tb.vhd:50:32:warning: static expression violates bounds [-Wruntime-error]
    variable d   : digito_t := 10;
                               ^
tipos_tb.vhd:50:32:error: out of bound expression
    variable d   : digito_t := 10;
                               ^
1
```

El rango no es un comentario: [GHDL](../glosario/01-diseno-digital.md#ghdl) lo comprueba. Aquí el valor es fijo y lo detecta al analizar; si
el valor se calculara durante la simulación, la detendría en el instante en que se sale.

## Qué queda visto

Los tipos que aparecen en el resto del curso y cómo se ven sus valores: `std_logic` y sus nueve valores
(con `'U'` y `'X'` como avisos), los vectores y sus rangos, `unsigned`/`signed` como números, enteros
con rango, `boolean`, enumerados para estados, `array` como ROM, `record` y las conversiones de
`numeric_std`. Las señales de un bit y el efecto de dos escritores sobre una misma señal se practican en
el [Lab — Señales internas y concurrencia](02-lab-senales-internas.md); los vectores, `unsigned` y las
ROM, en el módulo de diseño combinacional
([M03](../M03-diseno-combinacional/README.md)); los enumerados, en el de máquinas de estados
([M05](../M05-maquinas-de-estados/README.md)).
