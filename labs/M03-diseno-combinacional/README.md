# M03 — Diseño combinacional

[← Página anterior](../M02-introduccion-vhdl/03-tipos-de-datos.md) · [Siguiente página →](00-describir-combinacional.md)

Con las puertas y los tipos de los módulos anteriores ya se puede describir cualquier función; este
módulo enseña a describir los **bloques combinacionales** que aparecen en todo diseño real
([multiplexores](../glosario/03-combinacional.md#multiplexor), [decodificadores](../glosario/03-combinacional.md#decodificador) y [comparadores](../glosario/03-combinacional.md#comparador)) con los operadores, las [asignaciones concurrentes](../glosario/02-lenguaje-vhdl.md#asignacion-concurrente) y los
procesos de VHDL, y a hacerlo **sin crear [latches](../glosario/03-combinacional.md#latch)**: circuitos cuya salida depende solo de las entradas
de ahora. Cada bloque se simula con su [testbench](../glosario/01-diseno-digital.md#testbench), se mira en el esquema de [Yosys](../glosario/01-diseno-digital.md#yosys) y se mueve en la placa
virtual.

## Qué aprenderás

- Elegir entre `when … else` (prioridad) y `with … select` (tabla) y reconocer en el esquema qué circuito sale de cada uno.
- Escribir una [tabla de verdad](../glosario/01-diseno-digital.md#tabla-de-verdad) como `with … select` o como una [ROM](../glosario/03-combinacional.md#rom-constante) constante indexada con `to_integer(unsigned(d))`.
- Hacer aritmética con `unsigned` sin perder el acarreo (`resize` antes de operar).
- Escribir un [proceso combinacional](../glosario/03-combinacional.md#proceso-combinacional) con `process(all)` y [valores por defecto](../glosario/03-combinacional.md#valor-por-defecto), y reconocer el latch involuntario en el aviso de `ghdl --synth`.
- Probar un bloque combinacional entero (16 o 256 casos) con un [modelo de referencia](../glosario/06-simulacion.md#modelo-de-referencia) y en un orden que destape la memoria.

## Teoría

La teoría completa está en [Describir lógica combinacional](00-describir-combinacional.md). Aquí va lo
justo para cada lab, con una demostración corta que se puede seguir en la terminal del Codespace. Los
ficheros de las demostraciones están en `ejercicios/M03-00-demos/`.

### Asignaciones concurrentes y multiplexores

Una asignación concurrente es un cable siempre activo. `when … else` decide por condiciones en orden (el
«ternario» de VHDL); `with … select`, por tabla. Las dos describen multiplexores.

**Qué se demuestra:** el multiplexor más pequeño, 2 a 1 de 1 bit, y lo que [GHDL](../glosario/01-diseno-digital.md#ghdl) ve en él. Se deja para
el lab el de 4 entradas y la comparación entre las dos formas.

```vhdl
-- ejercicios/M03-00-demos/mux2.vhd
  y <= b when s = '1' else a;  -- el «ternario» de VHDL
```

Entra en `ejercicios/M03-00-demos` y crea la carpeta de trabajo `build/`:

```bash
cd ejercicios/M03-00-demos
mkdir -p build
```

Analiza `mux2.vhd`:

```bash
ghdl -a --std=08 --workdir=build mux2.vhd
```

Sintetiza `mux2` a Verilog:

```bash
ghdl --synth --std=08 --workdir=build --out=verilog mux2
```

```text
module mux2
  (input  a,
   input  b,
   input  s,
   output y);
  wire n1_o;
  assign y = n1_o;
  /* mux2.vhd:14:10  */
  assign n1_o = s ? b : a;
endmodule
```

**Cómo se lee:** una línea de VHDL, un multiplexor (`s ? b : a`), con el número de línea del VHDL del que
sale. **Qué señalar:** el `when … else` no es un `if` que se ejecuta: es un componente.

La pregunta que abre el lab: **con cuatro entradas de 4 bits, ¿sale el mismo circuito con `when … else`
que con `with … select`? ¿Y qué pasa si falta el último `else`?**

→ Ahora tú: [M03-01 — Multiplexor](01-lab-multiplexor.md).

### Decodificadores: una tabla de verdad

Un decodificador traduce un código a otro. Su descripción natural es la tabla de verdad, fila a fila, con
`with … select` (y `when others` para lo que no se ha escrito).

**Qué se demuestra:** un decodificador 2 a 4 (cada valor de la entrada enciende una salida) y su
testbench. Se deja para el lab el [display](../glosario/03-combinacional.md#display-7-segmentos) de 7 segmentos y la ROM.

```vhdl
-- ejercicios/M03-00-demos/dec2a4.vhd
  with e select s <=
    "0001" when "00",
    "0010" when "01",
    "0100" when "10",
    "1000" when others;
```

Crea la carpeta de trabajo `build/`:

```bash
mkdir -p build
```

Analiza `dec2a4.vhd` y `dec2a4_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build dec2a4.vhd dec2a4_tb.vhd
```

Elabora `dec2a4_tb`:

```bash
ghdl -e --std=08 --workdir=build dec2a4_tb
```

Simula:

```bash
ghdl -r --std=08 --workdir=build dec2a4_tb --assert-level=error
echo $?
```

```text
dec2a4_tb.vhd:24:7:@10ns:(report note): e=00 -> s=0001
dec2a4_tb.vhd:24:7:@20ns:(report note): e=01 -> s=0010
dec2a4_tb.vhd:24:7:@30ns:(report note): e=10 -> s=0100
dec2a4_tb.vhd:24:7:@40ns:(report note): e=11 -> s=1000
dec2a4_tb.vhd:32:5:@50ns:(report note): dec2a4: 4 casos OK
simulation finished @50ns
0
```

**Cómo se lee:** cada fila de la tabla aparece tal cual en la salida, una cada 10 ns. **Qué señalar:** el
testbench recorre **todas** las entradas; con 2 bits son 4, con 4 bits serán 16.

La pregunta que abre el lab: **para un display de 7 segmentos, ¿qué se hace con las entradas de 10 a 15,
que no son cifras? ¿Y cómo se sabe que ninguna de las 16 filas tiene un bit cambiado?**

→ Ahora tú: [M03-02 — Decodificador de 7 segmentos](02-lab-decodificador-7-segmentos.md).

### Procesos combinacionales y comparadores

Un proceso es una sentencia concurrente más; por dentro se lee de arriba abajo, se reevalúa en cada
evento (`process(all)`) y una señal asignada dos veces se queda con la última. Con un valor por defecto
al principio, toda salida tiene valor en todos los caminos.

**Qué se demuestra:** la misma salida «`a = b`» escrita fuera de un proceso y dentro de uno, y que la
[síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) da lo mismo. Se deja para el lab el comparador completo y el latch.

```vhdl
-- ejercicios/M03-00-demos/igual4.vhd
  igual_c <= '1' when a = b else '0';

  comparar: process(all)
  begin
    igual_p <= '0';             -- valor por defecto
    if a = b then
      igual_p <= '1';           -- asignada dos veces: gana la última que se ejecuta
    end if;
  end process comparar;
```

Crea la carpeta de trabajo `build/`:

```bash
mkdir -p build
```

Analiza `igual4.vhd`:

```bash
ghdl -a --std=08 --workdir=build igual4.vhd
```

Sintetiza `igual4` a Verilog:

```bash
ghdl --synth --std=08 --workdir=build --out=verilog igual4
```

```text
module igual4
  (input  [3:0] a,
   input  [3:0] b,
   output igual_c,
   output igual_p);
  wire n3_o;
  wire n4_o;
  wire n7_o;
  wire n10_o;
  assign igual_c = n4_o;
  assign igual_p = n10_o;
  /* igual4.vhd:15:25  */
  assign n3_o = a == b;
  /* igual4.vhd:15:18  */
  assign n4_o = n3_o ? 1'b1 : 1'b0;
  /* igual4.vhd:20:10  */
  assign n7_o = a == b;
  /* igual4.vhd:20:5  */
  assign n10_o = n7_o ? 1'b1 : 1'b0;
endmodule
```

**Cómo se lee:** las dos formas dan el mismo circuito: un comparador `a == b` y un multiplexor que elige
`'1'` o `'0'`. El proceso no es más lento ni «secuencial»: es otra forma de escribir lo mismo.
**Qué señalar:** el `igual_p <= '0'` del principio no produce ningún pulso; solo cuenta la última asignación.

La pregunta que abre el lab: **¿qué pasa si quitas el valor por defecto y una rama del `if` se olvida de
asignar una salida? ¿Lo detecta el testbench?**

→ Ahora tú: [M03-03 — Comparador con un proceso](03-lab-comparador-con-proceso.md).

## Páginas

<!-- gen:paginas -->
| # | Página | Qué hay |
|---|--------|---------|
| 00 | [Describir lógica combinacional](00-describir-combinacional.md) | Operadores, when…else, with…select, process(all) con if y case, y la regla que evita latches |
| 01 | [Lab — Multiplexor](01-lab-multiplexor.md) | Un multiplexor 4 a 1 escrito con when…else y con with…select, su esquema, y una [ALU](../glosario/03-combinacional.md#alu) de 4 bits que es un multiplexor de operaciones |
| 02 | [Lab — Decodificador de 7 segmentos](02-lab-decodificador-7-segmentos.md) | Un decodificador BCD a 7 segmentos en el display de la [placa virtual](../glosario/01-diseno-digital.md#placa-virtual); lo amplías tú a hexadecimal |
| 03 | [Lab — Comparador con un proceso](03-lab-comparador-con-proceso.md) | Un comparador de 4 bits con process(all), el latch que aparece al olvidar una rama y un [codificador de prioridad](../glosario/03-combinacional.md#codificador-de-prioridad) con case |

→ Empieza por **[00 — Describir lógica combinacional](00-describir-combinacional.md)**.
<!-- /gen:paginas -->

## Conclusiones del módulo

### Qué es el diseño combinacional

Describir circuitos cuya salida depende solo de las entradas de ahora. En VHDL hay tres formas, y las
tres son hardware que funciona siempre y en paralelo:

| Forma | Cuándo | Qué sale en el esquema |
|-------|--------|------------------------|
| `when … else` | Decisiones con prioridad | Cadena de `$mux` (3 en el `mux4`) |
| `with … select` / ROM constante | Tablas | Un `$pmux` (`mux4_sel`, `bcd7`) o una memoria (`found ROM` en `hex7`) |
| `process(all)` con `if` / `case` | Decisiones anidadas | `$eq`, `$gt` y `$mux` (comparador: 7 celdas) |

### Cómo debe ser

| Requisito | Dónde lo has visto |
|-----------|--------------------|
| Un valor para todas las combinaciones de la entrada | `others` y último `else` en el multiplexor; 10–15 apagado en el display |
| Toda salida asignada en todos los caminos de un proceso | Valores por defecto en el comparador y en el codificador de prioridad |
| `process(all)` | `process(a)` hace que simulación y circuito no coincidan |
| [Ancho decidido](../glosario/03-combinacional.md#ancho-y-resize) antes de operar | `resize(a, 5) + resize(b, 5)` en la ALU |
| Probado entero, con esperado y obtenido en cada mensaje | 8, 16, 11, 256 y 16 casos |

### Dónde se rompe

| Fallo | Cómo se detecta |
|-------|-----------------|
| Falta `others` | `missing choice(s)` al analizar |
| Falta el último `else` o una asignación en una rama | `latch infered for net …` en `ghdl --synth`; la simulación puede no verlo |
| Una fila de la tabla con un bit cambiado | El testbench con la cifra en el mensaje; en la placa «parece bien» |
| [Lista de sensibilidad](../glosario/03-combinacional.md#lista-de-sensibilidad) incompleta | Falla la simulación; la síntesis no avisa |
| `case?` con `'-'` | La simulación pasa; `ghdl --synth` avisa `choice with meta-value is ignored` |

### En una frase

> 🔑 Lo combinacional no recuerda nada: toda salida con valor en todos los casos, `process(all)`, y el
> testbench y el aviso de `ghdl --synth` para comprobar que es así.
