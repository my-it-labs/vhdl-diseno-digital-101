# Sistemas digitales y álgebra de Boole

[← Página anterior](README.md) · [Siguiente página →](01-lab-simular-sin-placa.md)

Antes de escribir VHDL hace falta saber **qué** se describe: un circuito que trabaja con ceros y unos,
hecho de [puertas lógicas](../glosario/01-diseno-digital.md#puerta-logica), cuyo comportamiento se escribe con [álgebra de Boole](../glosario/01-diseno-digital.md#algebra-de-boole). Esta página reúne esa base:
qué es un [sistema digital](../glosario/01-diseno-digital.md#sistema-digital), las operaciones y leyes del álgebra de Boole, las puertas y su operador en
VHDL, cómo se simplifica una función con un [mapa de Karnaugh](../glosario/01-diseno-digital.md#mapa-de-karnaugh) y la diferencia entre un circuito
combinacional y uno secuencial. Los labs del módulo la practican con [GHDL](../glosario/01-diseno-digital.md#ghdl).

## Sistema digital

Un **sistema digital** representa la información con un número finito de valores. En la práctica, con
dos: **0** y **1**. Cada uno de esos valores es un **bit**.

| | Analógico | Digital |
|---|-----------|---------|
| Valores | Continuos: cualquier tensión entre 0 V y 3,3 V significa algo distinto | Dos niveles: «bajo» = 0 y «alto» = 1 |
| Ruido | Se suma a la señal y cambia el valor | Mientras no cruce el umbral, no cambia nada |
| Ejemplo | Un potenciómetro, el micrófono de un teléfono | Un interruptor, un pin de una FPGA |

Lo que hace robusto a un circuito digital es que cada nivel es un **rango**, no un valor exacto:

```text
 3,3 V ┬──────────────
       │   «1» (alto)        cualquier tensión aquí es un 1
 2,0 V ┼──────────────
       │   zona prohibida    ni 0 ni 1: un circuito bien diseñado no se queda aquí
 0,8 V ┼──────────────
       │   «0» (bajo)        cualquier tensión aquí es un 0
   0 V ┴──────────────
```

Los umbrales del dibujo son los típicos de la lógica de 3,3 V; cada familia de circuitos tiene los suyos.

Un bit solo da para dos cosas. Para un número se agrupan varios bits en un **[bus](../glosario/01-diseno-digital.md#bit-y-bus)**: un conjunto de cables
que se leen juntos. Con `n` bits hay `2^n` combinaciones.

| Bus | Combinaciones | Ejemplo |
|-----|---------------|---------|
| 1 bit | 2 | un interruptor |
| 4 bits | 16 | un dígito hexadecimal (`0`…`F`) |
| 8 bits | 256 | un byte |

En VHDL, un bit es un `std_logic` y un bus, un `std_logic_vector`. Un `std_logic` no tiene solo `'0'` y
`'1'`: tiene [nueve valores](../glosario/02-lenguaje-vhdl.md#std-logic) para que la simulación pueda decir cosas que en el circuito real no se ven.
El que vas a encontrar en este módulo es **`'U'`** (*uninitialized*): una salida que nadie ha asignado.
Los tipos se estudian a fondo en M02.

## Álgebra de Boole

El **álgebra de Boole** trabaja con variables que solo valen 0 o 1 y tres operaciones básicas. En esta
página `a'` es NOT a, `a·b` (o `ab`) es AND y `a + b` es OR.

| Operación | Notación | Vale 1 cuando… | En VHDL |
|-----------|----------|----------------|---------|
| NOT (complemento) | `a'` | `a` vale 0 | `not a` |
| AND (producto) | `a·b` | las dos valen 1 | `a and b` |
| OR (suma) | `a + b` | alguna vale 1 | `a or b` |

Una **función lógica** asigna una salida (0 o 1) a cada combinación de entradas. Se escribe de dos formas
[equivalentes](../glosario/01-diseno-digital.md#equivalencia): como **[tabla de verdad](../glosario/01-diseno-digital.md#tabla-de-verdad)** (una fila por combinación) o como **expresión**. Con 3 entradas,
la tabla tiene `2^3 = 8` filas; con 4, 16.

### Leyes útiles para simplificar

Simplificar es encontrar una expresión **más corta que haga lo mismo**: menos puertas, menos cables. Estas
son las leyes que más se usan:

| Ley | Forma AND | Forma OR |
|-----|-----------|----------|
| Identidad | `a·1 = a` | `a + 0 = a` |
| Elemento nulo | `a·0 = 0` | `a + 1 = 1` |
| Complemento | `a·a' = 0` | `a + a' = 1` |
| Idempotencia | `a·a = a` | `a + a = a` |
| Doble negación | `(a')' = a` | |
| Distributiva | `a·(b + c) = ab + ac` | `a + bc = (a + b)(a + c)` |
| Absorción | `a·(a + b) = a` | `a + ab = a` |
| [De Morgan](../glosario/01-diseno-digital.md#de-morgan) | `(ab)' = a' + b'` | `(a + b)' = a'·b'` |
| Consenso | `ab + a'c + bc = ab + a'c` | |

Un ejemplo con la que más se usa al simplificar a mano, la de **combinar** dos términos que solo se
diferencian en una variable (es distributiva + complemento + identidad):

```text
ab'c + abc  = ac·(b' + b)   distributiva: sale factor común ac
            = ac·1          complemento: b' + b = 1
            = ac            identidad
```

La **absorción** dice que un término que ya está «cubierto» por otro sobra: en `a + ab`, si `a` vale 1
la salida ya es 1 y `ab` no añade nada. El **consenso** es la misma idea con un término menos evidente:
en `ab + a'c + bc`, el término `bc` solo vale 1 cuando `b = c = 1`, y entonces o `a = 1` (lo cubre `ab`) o
`a = 0` (lo cubre `a'c`). Sobra.

**De Morgan** es la que permite pasar de AND a OR: negar un AND es hacer el OR de las negaciones. Por eso
con una sola clase de puerta (solo NAND, o solo NOR) se puede construir cualquier circuito.

## Puertas lógicas

Cada operación del álgebra de Boole es una **puerta lógica**: un circuito con una o dos entradas y una
salida. En VHDL, cada puerta es un **operador**. La tabla da su símbolo IEC (el rectángulo con un rótulo
dentro, que es como lo dibujan muchas herramientas), su operador y su tabla de verdad para las cuatro
combinaciones de `a` y `b`:

| Puerta | Rótulo IEC | En VHDL | `a=0 b=0` | `a=0 b=1` | `a=1 b=0` | `a=1 b=1` | Vale 1 cuando… |
|--------|:----------:|---------|:---------:|:---------:|:---------:|:---------:|----------------|
| AND | `&` | `a and b` | 0 | 0 | 0 | 1 | las dos valen 1 |
| OR | `≥1` | `a or b` | 0 | 1 | 1 | 1 | alguna vale 1 |
| NOT | `1` (con círculo) | `not a` | 1 | 1 | 0 | 0 | `a` vale 0 (`b` no interviene) |
| NAND | `&` (con círculo) | `a nand b` | 1 | 1 | 1 | 0 | no valen 1 las dos |
| NOR | `≥1` (con círculo) | `a nor b` | 1 | 0 | 0 | 0 | las dos valen 0 |
| XOR | `=1` | `a xor b` | 0 | 1 | 1 | 0 | son distintas |
| XNOR | `=` | `a xnor b` | 1 | 0 | 0 | 1 | son iguales |

El círculo en la salida significa «negada»: NAND es un AND seguido de un NOT.

En VHDL, una puerta se escribe como una **asignación** a una señal de salida:

```vhdl
y <= a and b;          -- y está conectada siempre a la salida de una puerta AND
z <= not (a or b);     -- un NOR escrito con OR y NOT: mismo circuito que a nor b
```

> [!WARNING]
> En VHDL `and`, `or`, `nand`, `nor`, `xor` y `xnor` **no tienen prioridad entre sí**: `a and b or c` no
> es «primero el AND» como en otros lenguajes, es un **error de compilación**
> (`only one type of logical operators may be used to combine relation`). Al mezclarlos, paréntesis
> siempre: `(a and b) or c`. `not` sí va antes que todos: `not a and b` es `(not a) and b`, **no** un NAND.

## Combinacional frente a secuencial

| | Combinacional | Secuencial |
|---|---------------|------------|
| La salida depende de… | las entradas **de ahora** | las entradas y lo que **recuerda** (su estado) |
| Memoria | Ninguna | Sí: [flip-flops](../glosario/04-secuencial.md#flip-flop-d) que guardan bits |
| Reloj | No | Sí: el estado cambia en el **flanco** del reloj |
| Ejemplos | Puertas, sumador, [multiplexor](../glosario/03-combinacional.md#multiplexor), [decodificador](../glosario/03-combinacional.md#decodificador) | Registro, [contador](../glosario/04-secuencial.md#contador), [máquina de estados](../glosario/05-maquinas-de-estados.md#maquina-de-estados) |
| En el curso | M01, M02, M03 | M04, M05 |

```mermaid
flowchart LR
  subgraph C["Combinacional: salida = f(entradas ahora)"]
    E1[entradas] --> F[puertas] --> S1[salida]
  end
  subgraph Q["Secuencial: salida = f(entradas, estado)"]
    E2[entradas] --> G[puertas] --> R["flip-flops (estado)"]
    R --> G
    CLK[reloj] --> R
    R --> S2[salida]
  end
```

Un [circuito combinacional](../glosario/01-diseno-digital.md#combinacional-secuencial) responde a la tabla de verdad, sin más: mismas entradas, misma salida, siempre.
Un secuencial puede dar salidas distintas con las mismas entradas, porque depende de lo que pasó antes:
un contador con la entrada «cuenta» a 1 da 3 y, un flanco de reloj después, 4. El VHDL secuencial empieza
en M04; en este módulo todo es combinacional.

## Mapa de Karnaugh

Un **mapa de Karnaugh** es la tabla de verdad dibujada de forma que las casillas **vecinas solo se
diferencian en una variable**. Así, la ley de combinar (`ab'c + abc = ac`) se ve a simple vista: dos unos
vecinos son un término con una variable menos.

Ejemplo con 3 variables: `f(a, b, c)` vale 1 en las filas 0, 2, 4, 5 y 6.

| Fila | a b c | f |
|-----:|:-----:|:-:|
| 0 | 0 0 0 | 1 |
| 1 | 0 0 1 | 0 |
| 2 | 0 1 0 | 1 |
| 3 | 0 1 1 | 0 |
| 4 | 1 0 0 | 1 |
| 5 | 1 0 1 | 1 |
| 6 | 1 1 0 | 1 |
| 7 | 1 1 1 | 0 |

En el mapa, `a` va en las filas y `bc` en las columnas, en orden **Gray** (00, 01, 11, 10): cada columna
cambia un solo bit respecto a la de al lado, y la última es vecina de la primera (el mapa «da la vuelta»).

```text
              bc
           00   01   11   10
         ┌────┬────┬────┬────┐
  a = 0  │ 1  │ 0  │ 0  │ 1  │      filas 0, 1, 3, 2
         ├────┼────┼────┼────┤
  a = 1  │ 1  │ 1  │ 0  │ 1  │      filas 4, 5, 7, 6
         └────┴────┴────┴────┘
```

Se agrupan los unos en rectángulos de 1, 2, 4 u 8 casillas, lo más grandes posible, hasta cubrirlos todos
(un uno puede estar en dos grupos):

1. **Columnas 00 y 10, las dos filas** (filas 0, 2, 4, 6): un grupo de cuatro que «da la vuelta» por los
   bordes. Dentro del grupo cambian `a` y `b`; solo `c` vale siempre 0 → **`c'`**.
2. **Fila `a = 1`, columnas 00 y 01** (filas 4 y 5): un grupo de dos. Cambia `c`; se quedan `a = 1` y
   `b = 0` → **`ab'`**.

```text
f = c' + ab'
```

De cinco términos de tres variables (la [forma canónica](../glosario/01-diseno-digital.md#forma-canonica), un término por cada 1) a dos términos. Cada grupo
de 2 quita una variable; uno de 4, dos; uno de 8, tres. Lo que garantiza que la simplificación es correcta
no es el dibujo, sino probar **todas** las filas: con un [testbench exhaustivo](../glosario/01-diseno-digital.md#barrido-exhaustivo), como en el lab 03.

> [!NOTE]
> Karnaugh funciona bien a mano hasta 4 variables. Con más, las herramientas de [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) simplifican con
> algoritmos (Quine-McCluskey, ESPRESSO, ABC). En VHDL no hace falta escribir la forma mínima: la
> herramienta la busca. Simplificar sirve para **entender** el circuito y para comprobar que dos
> descripciones son equivalentes.

## Del VHDL al circuito: FPGA y simulación

Un diseño VHDL termina, en un proyecto real, dentro de una **FPGA**: un chip con miles de bloques
configurables. Los dos que importan aquí:

| Recurso | Qué es | Qué hace con tu VHDL |
|---------|--------|----------------------|
| **[LUT](../glosario/01-diseno-digital.md#lut)** (*look-up table*) | Una tablita de verdad de 4 a 6 entradas, programable | Cualquier función combinacional de pocas entradas cabe en **una** LUT, sea cual sea su expresión |
| **Flip-flop** | Un bit de memoria que se actualiza en el flanco del reloj | El estado de los circuitos secuenciales |

En este curso no hay FPGA: todo se **simula** con GHDL. Simular no es [emular](../glosario/01-diseno-digital.md#simular-no-es-emular): GHDL no imita un chip
concreto, sino que **calcula** lo que tu descripción dice que hace, en un tiempo simulado (`10 ns`,
`20 ms`) que no tiene nada que ver con lo que tarda tu ordenador. Lo que se comprueba así es la
**lógica**; los retardos reales de las puertas, el consumo o si cabe en un chip son otra fase del proyecto.

La [placa virtual](../placa-virtual.md) del curso deja **jugar** con el diseño simulado como si estuviera en
una placa (interruptores, LEDs), y el esquema de [Yosys](../glosario/01-diseno-digital.md#yosys) enseña qué puertas salen del VHDL. Lo que
**garantiza** que el diseño es correcto es el [testbench](../glosario/01-diseno-digital.md#testbench).

| Bullet del temario | Dónde se practica |
|--------------------|-------------------|
| Sistemas digitales | Esta página; el primer circuito simulado en [01 — Simular un circuito sin placa](01-lab-simular-sin-placa.md) |
| Álgebra de Boole | Esta página; De Morgan y simplificación en [03 — Simplificar funciones](03-lab-simplificar-funciones.md) |
| Circuitos combinacionales | Todo el módulo (puertas y funciones) |
| Circuitos secuenciales | Esta página como adelanto; se diseñan en M04 |
