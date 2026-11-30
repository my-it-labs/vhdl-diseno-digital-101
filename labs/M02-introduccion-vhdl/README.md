# M02 — Introducción a VHDL

[← Página anterior](../M01-introduccion-diseno-digital/03-lab-simplificar-funciones.md) · [Siguiente página →](00-historia-y-conceptos.md)

En el módulo anterior el VHDL venía dado para mirar el circuito; aquí se aprende a **leerlo y
escribirlo**: las dos piezas de todo diseño (la [entity](../glosario/02-lenguaje-vhdl.md#entity) con sus patillas y la [architecture](../glosario/02-lenguaje-vhdl.md#architecture) con lo de
dentro), los [cables internos](../glosario/02-lenguaje-vhdl.md#senal-interna) que unen las puertas y los tipos de datos con los que se declara cada
señal. Es el tramo en el que se pasa de «pensar en un programa» a «describir un circuito».

## Qué aprenderás

- Leer un diseño VHDL pieza a pieza: patillas, modo, tipo, zona de declaraciones y sentencias.
- [Analizar, elaborar](../glosario/01-diseno-digital.md#flujo-ghdl) y simular con los comandos de [GHDL](../glosario/01-diseno-digital.md#ghdl) explícitos, y saber qué deja cada fase.
- Reconocer los errores de sintaxis más comunes por su mensaje real y arreglarlos.
- Unir puertas con señales internas y comprobar que el orden de las sentencias no cambia el circuito.
- Detectar dos trampas reales: una lista con comas que cambia el tipo y una señal con [dos escritores](../glosario/02-lenguaje-vhdl.md#doble-driver).
- Elegir el tipo de cada señal (`std_logic`, vectores, `unsigned`/`signed`, [enteros con rango](../glosario/02-lenguaje-vhdl.md#entero-con-rango),
  enumerados) y convertir entre ellos.
- Escribir tú un semirrestador y un restador completo a partir de su [testbench](../glosario/01-diseno-digital.md#testbench).

## Teoría

La historia del lenguaje, la [concurrencia](../glosario/02-lenguaje-vhdl.md#asignacion-concurrente), las unidades de diseño, el flujo analizar → elaborar →
simular y la diferencia entre simulación y [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) están en
[00 — Historia y conceptos de VHDL](00-historia-y-conceptos.md). Aquí, lo justo para cada lab.

> [!IMPORTANT]
> VHDL describe hardware, no un programa. Cada sentencia de una architecture es una pieza del
> circuito que funciona siempre y a la vez que las demás.

### Bloque 1 — Entity y architecture

Una **entity** es la caja vista desde fuera: su nombre y sus patillas, cada una con su modo (`in`,
`out`) y su tipo. Una **architecture** es lo de dentro: entre `is` y `begin`, las declaraciones;
entre `begin` y `end`, las sentencias. La entity es el contrato; puede haber varias architectures que
lo cumplan.

| Pieza VHDL | En un chip |
|------------|------------|
| `entity … port (…)` | El patillaje de la hoja de datos |
| `architecture rtl of …` | El circuito de dentro |
| `entity work.X` en un testbench | Soldar el chip `X` en el banco de pruebas |

**Demo: qué circuito sale de la entity y la architecture.** Se demuestra que la entity se convierte
en las patillas de un circuito real y cada sentencia de la architecture en una puerta. El lab lo
trabaja por otra puerta: leer, simular y romper.

Qué vamos a ver: el semisumador del lab convertido en circuito por la síntesis.

En la carpeta del ejercicio: analiza solo el diseño.

```bash
cd ejercicios/M02-01-entity-y-architecture
mkdir -p build
ghdl -a --std=08 --workdir=build semisumador.vhd
```

Pide el circuito que describe, en Verilog:

```bash
ghdl --synth --std=08 --workdir=build --out=verilog semisumador
```

[Ficha de `ghdl --synth`](../comandos-lab.md#ghdl-synth)

Resultado:

```text
module semisumador
  (input  a,
   input  b,
   output s,
   output cout);
  wire n2_o;
  wire n3_o;
  assign s = n2_o;
  assign cout = n3_o;
  /* semisumador.vhd:19:13  */
  assign n2_o = a ^ b;
  /* semisumador.vhd:20:13  */
  assign n3_o = a & b;
endmodule
```

Cómo se lee:

| Parte del Verilog | De dónde sale |
|-------------------|---------------|
| `input a`, `input b`, `output s`, `output cout` | El `port` de la entity, con su modo |
| `assign n2_o = a ^ b;` (línea 19) | `s <= a xor b;` de la architecture |
| `assign n3_o = a & b;` (línea 20) | `cout <= a and b;` |

Qué señalar en pantalla: las patillas aparecen antes que cualquier puerta, igual que la entity va
antes que la architecture, y cada puerta lleva la línea del VHDL de la que sale.

La pregunta que abre el lab: si la entity es un contrato, **¿qué hace el compilador cuando la
architecture intenta escribir en una patilla de entrada, o cuando el nombre del `end` no coincide?**

**Ahora tú: [M02-01 — Entity y architecture](01-lab-entity-y-architecture.md).** Lees el semisumador
pieza a pieza, lo analizas, lo elaboras y lo simulas, lo ves en [Surfer](../glosario/01-diseno-digital.md#surfer), lo rompes con cuatro errores
típicos, lo montas en la placa y escribes tú un semirrestador.

### Bloque 2 — Señales internas y concurrencia

Una **señal** es un cable. Si está en el `port`, es una patilla; si se declara con `signal` entre
`is` y `begin`, es un cable interno que une puertas dentro del diseño. Cada `x <= …;` entre `begin` y
`end` es una **asignación concurrente**: una puerta conectada siempre, que el simulador recalcula
cuando cambia algo de lo que lee.

| | Señal | [Variable](../glosario/03-combinacional.md#variable) (más adelante, en procesos) |
|---|-------|--------------------------------------|
| Qué es | Un cable | Un valor de trabajo del simulador |
| Se asigna con | `<=` | `:=` |
| Se ve en Surfer | Sí | No |

**Demo: cada sentencia concurrente es una pieza que funciona por su cuenta.** Se demuestra que GHDL
convierte cada línea de la architecture en un proceso independiente. El lab lo comprueba reordenando
las líneas.

Qué vamos a ver: el árbol del circuito elaborado del sumador completo, con sus procesos.

En la carpeta del ejercicio del lab 02:

```bash
cd /workspaces/vhdl-diseno-digital-101/ejercicios/M02-02-senales-internas
mkdir -p build
```

Analiza `sumador_completo.vhd` y `sumador_completo_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build sumador_completo.vhd sumador_completo_tb.vhd
```

Elabora `sumador_completo_tb`:

```bash
ghdl -e --std=08 --workdir=build sumador_completo_tb
```

`--disp-tree=proc` dibuja la jerarquía con los procesos antes de simular:

```bash
ghdl -r --std=08 --workdir=build sumador_completo_tb --disp-tree=proc --assert-level=error
```

[Ficha de `ghdl -r`](../comandos-lab.md#ghdl-r)

Resultado:

```text
sumador_completo_tb [entity]
`-sim [arch]
  +-dut [instance]
  | `-sumador_completo [entity]
  |   `-rtl [arch]
  |     +-P0 [process]
  |     +-P1 [process]
  |     +-P2 [process]
  |     +-P3 [process]
  |     `-P4 [process]
  `-estimulos [process]
std.standard [package]
std.textio [package]
ieee.std_logic_1164 [package]
std.env [package]
sumador_completo_tb.vhd:44:5:@90ns:(report note): sumador_completo: 8 casos OK
simulation finished @90ns
```

Cómo se lee:

| Línea | Qué es |
|-------|--------|
| `dut [instance]` → `rtl [arch]` | El sumador completo colocado dentro del testbench |
| `P0` … `P4` | Las cinco sentencias concurrentes: cinco procesos, uno por puerta |
| `estimulos [process]` | El proceso del testbench que pone los casos |
| Los `[package]` | Las librerías que se usan (`std_logic_1164`, `std.env`…) |

Qué señalar en pantalla: los cables internos (`s1`, `c1`, `c2`) no aparecen como piezas, porque son
lo que une `P0`…`P4`; y las cinco piezas están al mismo nivel, ninguna «va antes».

La pregunta que abre el lab: si las cinco sentencias son piezas independientes, **¿qué pasa si dos de
ellas escriben el mismo cable?**

**Ahora tú: [M02-02 — Señales internas y concurrencia](02-lab-senales-internas.md).** Lees el sumador
completo con sus cables internos, los ves en Surfer, reordenas las líneas, rompes el diseño con una
coma que cambia el tipo y con dos escritores para una señal, y escribes tú un restador completo.

### Bloque 3 — Tipos de datos

VHDL tiene **[tipado fuerte](../glosario/02-lenguaje-vhdl.md#tipado-fuerte)**: cada señal tiene un tipo y no se mezclan sin una conversión explícita.

| Tipo | Para qué | Paquete |
|------|----------|---------|
| `std_logic` | Un bit de cable, con [9 valores](../glosario/02-lenguaje-vhdl.md#std-logic) (`'U'`, `'X'`, `'0'`, `'1'`, `'Z'`…) | `ieee.std_logic_1164` |
| `std_logic_vector(7 downto 0)` | Un [bus](../glosario/01-diseno-digital.md#bit-y-bus) de bits, sin valor numérico | `ieee.std_logic_1164` |
| `unsigned`, `signed` | Un bus que es un número (se suma, se compara) | `ieee.numeric_std` |
| `integer range 0 to 9`, `natural` | Enteros, con el rango que necesitas | de serie |
| `boolean` | `true` / `false`: el resultado de una comparación | de serie |
| `type estado_t is (…)` | Estados con nombre | lo declaras tú |
| `array`, `record` | Tablas (una [ROM](../glosario/03-combinacional.md#rom-constante)) y estructuras | lo declaras tú |

La [Demo — Tipos de datos](03-tipos-de-datos.md) recorre cada uno con un testbench que imprime su
valor real: el mismo `"1111"` como 15 y como -1, una señal sin valor en `'U'`, dos escritores que dan
`'X'`, y el error real de olvidar `use ieee.numeric_std.all`.

## Páginas

<!-- gen:paginas -->
| # | Página | Qué hay |
|---|--------|---------|
| 00 | [Historia y conceptos de VHDL](00-historia-y-conceptos.md) | De dónde viene VHDL, para qué sirve, describir frente a programar, concurrencia y el flujo analizar-elaborar-simular |
| 01 | [Lab — Entity y architecture](01-lab-entity-y-architecture.md) | Analizas el semisumador pieza a pieza (patillas y contenido), lo simulas y escribes tú un semirrestador |
| 02 | [Lab — Señales internas y concurrencia](02-lab-senales-internas.md) | Un sumador completo con cables internos: el orden de las líneas no importa y una coma mal puesta cambia el tipo; escribes tú un restador completo |
| 03 | [Demo — Tipos de datos](03-tipos-de-datos.md) | Un testbench que imprime std_logic y sus 9 valores, vectores, unsigned, integer, boolean, enumerados, arrays y records |

→ Empieza por **[00 — Historia y conceptos de VHDL](00-historia-y-conceptos.md)**.
<!-- /gen:paginas -->

## Conclusiones del módulo

### Qué te llevas

| Concepto | Lo que has visto |
|----------|------------------|
| Entity | El contrato: patillas con modo y tipo. Una entrada no se puede escribir (`port "a" can't be assigned`) |
| Architecture | Declaraciones antes de `begin`, sentencias después. Puede haber varias por entity (`entity work.X(arq)`) |
| [Librería](../glosario/01-diseno-digital.md#libreria-work) `work` | Lo que se ha analizado, apuntado en `build/work-obj08.cf`. Reanalizar a medias deja unidades [obsoletas](../glosario/01-diseno-digital.md#unidad-obsoleta) |
| Señal interna | Un cable con nombre, con un solo escritor. No añade hardware: la síntesis da las mismas 5 celdas con o sin `s1` |
| Concurrencia | El orden de las líneas no importa: el sumador al revés sigue dando `8 casos OK` |
| Tipos | `std_logic` con 9 valores; `"1111"` es 15 como `unsigned` y -1 como `signed`; las conversiones son explícitas |

### Dónde se rompe

| Fallo | Quién lo para |
|-------|---------------|
| Sintaxis (`;`, nombre del `end`), escribir una entrada, olvidar `numeric_std` | El análisis (`ghdl -a`) |
| Una lista con comas que convierte `cin` en vector | El análisis, con un mensaje de tipos que hay que saber leer |
| Dos escritores para una señal | La simulación (`'X'` en algunos casos) y la síntesis (`multiple assignments`) |
| Un fallo de lógica (`or` por `xor`) | Solo el testbench con `assert` |
| Un fallo que no para la simulación | `--assert-level=error`, siempre |

### En una frase

> 🔑 En VHDL no se escribe un programa sino un circuito: la entity dice cómo se conecta, la architecture qué puertas y cables tiene, y todas funcionan a la vez.
