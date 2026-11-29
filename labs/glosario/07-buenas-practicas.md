# Glosario 7 — Buenas prácticas

[← Hoja anterior](06-simulacion.md) · [Índice del glosario](README.md)

Lo que hace que un diseño se pueda leer, reutilizar y cambiar sin romperlo: la jerarquía de entidades y
cómo se instancian, los packages, los números mágicos frente a constantes y generics, los nombres, las
etiquetas y la cabecera, el aplanado de la síntesis, la regresión y la revisión con una lista de
comprobación. Se presentan en M07.

---

<a id="mapa"></a>
## 1. El mapa de familias

✔ = lo usas en el curso · ○ = hermano que no usamos · ✘ = anti-patrón que se ve en un lab.

```text
Formas de instanciar una entidad
├── ✔ Instanciación directa: entity work.X ........... M02 a M07
└── ○ component: declarar la huella y después instanciar (código antiguo, IP de terceros)

Dónde poner un valor con nombre
├── ✔ constant en la arquitectura (solo esa entidad) . M07-00
├── ✔ generic en la entidad (lo decide quien instancia) · M04-03, M07-01, M07-02
├── ✔ constant en un package (lo comparten varias) ... M07-00
└── ✘ Número mágico suelto (49, 20000, 15) ........... M07-02

Cómo se comprueba un cambio
├── ✔ Testbench por pieza + regresión (scripts/probar-curso.sh, make test) · M07
├── ✔ ghdl --synth: latches y dobles drivers .......... M07-02
├── ✔ Revisión con la lista de comprobación .......... M07-02
└── ○ VSG (VHDL Style Guide): comprueba el estilo solo
```

<a id="comparacion-instanciar"></a>
### Comparación: `entity work.X` o `component`

| | ✔ `entity work.X` | ○ `component` |
|--|--|--|
| **Cómo funciona** | Se escribe solo la instancia; el compilador la comprueba contra la entidad real | Se declara la huella de la pieza y se instancia por su nombre |
| **Si la entidad cambia de puertos** | Error al analizar | Error al elaborar (más tarde) |
| **Cuándo se elige** | Código nuevo, un solo proyecto | Código antiguo, librerías de terceros, cajas negras (IP) cuya entidad no tienes |
| **En el curso** | `semisumador_01: entity work.semisumador port map (…)` | Solo como ejemplo en M07-00 |

---

## 2. Los conceptos

<a id="jerarquia"></a>
### Jerarquía de entidades

**Qué es:** un diseño partido en entidades que hacen una sola cosa y se montan unas dentro de otras con
instancias. Cada pieza en su fichero, con su testbench al lado.

**En el curso:** `sumador_tresbits` (estructural, 3 instancias de `sumador_completo`), cada `sumador_completo`
con dos `semisumador` y un OR (M07-01). Se navega en **Scopes** de Surfer y en
`ghdl -r … --disp-tree=inst`.

**Dónde se rompe:** una pieza de abajo rota hace fallar su testbench y todos los de arriba: por eso cada pieza
tiene el suyo, que dice cuál es.

**Lo usas en:** <!--usos:jerarquia-->[M07](../M07-buenas-practicas/README.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [01-lab](../M07-buenas-practicas/01-lab-modularidad-y-reutilizacion.md)<!--/usos-->

Relacionado: [instancia](#instancia) · [aplanado](#aplanado)

<a id="instancia"></a>
### Instancia

**Qué es:** colocar una entidad ya analizada dentro de otra y conectar sus puertos con `port map`.

**En el curso:** instanciación directa: `semisumador_01: entity work.semisumador port map (a => a, b => b, s => s1, cout => c1);`.
El `sumador_n` de «Constrúyelo tú» (M07-01) coloca N copias con `for … generate`, una por columna. Los
testbenches instancian el diseño como `dut`.

**Dónde se rompe:** analizar la instancia antes que la entidad (`unit "semisumador" not found in library
"work"`); renombrar los puertos del diseño y no el `port map` (`no declaration for "r"`, M07-02).

**Lo usas en:** <!--usos:instancia-->[01-lab](../M01-introduccion-diseno-digital/01-lab-simular-sin-placa.md) · [03-lab](../M01-introduccion-diseno-digital/03-lab-simplificar-funciones.md) · [02-lab](../M02-introduccion-vhdl/02-lab-senales-internas.md) · [01-lab](../M03-diseno-combinacional/01-lab-multiplexor.md) · [M06](../M06-simulacion-y-validacion/README.md) · [00-sim](../M06-simulacion-y-validacion/00-simulacion-y-testbench.md) · [01-lab](../M06-simulacion-y-validacion/01-lab-casos-dirigidos-y-exhaustivos.md) · [03-lab](../M06-simulacion-y-validacion/03-lab-testbench-de-un-diseno-ajeno.md) · [M07](../M07-buenas-practicas/README.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [01-lab](../M07-buenas-practicas/01-lab-modularidad-y-reutilizacion.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [comparación](#comparacion-instanciar) · [librería work](01-diseno-digital.md#libreria-work) · [DUT](06-simulacion.md#dut)

<a id="package"></a>
### Package

**Qué es:** una unidad con declaraciones compartidas (tipos, constantes, funciones) que cada fichero usa con
`use work.<nombre>.all;`.

**En el curso:** `ieee.std_logic_1164` e `ieee.numeric_std` son packages; M07-00 enseña `constantes_pkg` con
`FRECUENCIA_HZ`, `ANCHO_DATO` y el subtipo `dato_t`.

**Dónde se rompe:** como cualquier dependencia, el package se analiza **antes** que quien lo usa.

**Lo usas en:** <!--usos:package-->[00-bue](../M07-buenas-practicas/00-buenas-practicas.md)<!--/usos-->

Relacionado: [número mágico](#numero-magico)

<a id="numero-magico"></a>
### Número mágico

**Qué es:** un número suelto en el código (`if x1 = 49`), una decisión sin explicar: ¿por qué 49?, ¿qué pasa si
cambia el reloj?, ¿hay otro 49 que cambiar a la vez?

**En el curso:** el avisador heredado de M07-02; se sustituye por un nombre:
`if ciclos_r = CICLOS_POR_PASO - 1 then` (50 ciclos por paso, y el código lo dice) y por generics como
`CUENTA_MAX`.

**Dónde se rompe:** cambiar uno y olvidar el otro; o que nadie sepa qué representa.

**Lo usas en:** <!--usos:numero-magico-->[M07](../M07-buenas-practicas/README.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [generic](04-secuencial.md#generic) · [package](#package)

<a id="convenio-de-nombres"></a>
### Convenio de nombres

**Qué es:** un nombre dice qué es la señal **en el circuito** (`cuenta`, `aviso`, `acarreo`), y unos sufijos
fijos dicen algo más: `_n` activa a nivel bajo, `_r` registrada, `_i`/`_o` entrada/salida, `_t` tipo;
MAYÚSCULAS para constantes y generics.

**En el curso:** el avisador de M07-02 llega con `r`, `e`, `q`, `s`, `x1`, `x2`, `t`, `tmp` y una arquitectura
llamada `a`; la versión mejorada usa `cuenta_r`, `aviso`, `CICLOS_POR_PASO`.

**Dónde se rompe:** lo importante no es qué convenio, sino **uno** en todo el proyecto. Al renombrar puertos,
cambia también el `port map` del testbench y el `placa.yaml`.

**Lo usas en:** <!--usos:convenio-de-nombres-->[M07](../M07-buenas-practicas/README.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [etiqueta](#etiqueta)

<a id="etiqueta"></a>
### Etiqueta de proceso o instancia

**Qué es:** el nombre delante de un proceso o una instancia (`contador: process(clk)`,
`sumador_columna01: entity work.sumador_completo`). Sale en el árbol de instancias, en los Scopes de Surfer,
en el Verilog de la síntesis y en los mensajes de error.

**En el curso:** `registro`, `siguiente`, `divisor`, `contador_ms`, `estimulos`, `dut`, `sumador_columna01`…

**Dónde se rompe:** sin etiqueta, GHDL inventa un nombre (`P0`, `P1`…) y nadie sabe cuál es cuál.

**Lo usas en:** <!--usos:etiqueta-->[M07](../M07-buenas-practicas/README.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [01-lab](../M07-buenas-practicas/01-lab-modularidad-y-reutilizacion.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [jerarquía](#jerarquia)

<a id="cabecera"></a>
### Cabecera del fichero

**Qué es:** el comentario de arriba de cada diseño con lo que el código no dice: qué hace, puertos (unidades,
nivel activo), generics, supuestos, tiempos y con qué testbench se prueba.

**En el curso:** la de `base_tiempos.vhd` (M07-00 y M07-02): «genera un pulso de habilitación (tick) cada CICLOS
ciclos de reloj… tick es un ENABLE, no un reloj… el primer tick llega CICLOS + 1 flancos después de soltar rst».

**Dónde se rompe:** un comentario que repite la línea (`-- suma 1`) sobra; el que vale explica el porqué
(`-- 49 = 50 ciclos - 1: el contador empieza en 0`).

**Lo usas en:** <!--usos:cabecera-->[M07](../M07-buenas-practicas/README.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [01-lab](../M07-buenas-practicas/01-lab-modularidad-y-reutilizacion.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [número mágico](#numero-magico)

<a id="aplanado"></a>
### Aplanado (flatten)

**Qué es:** la síntesis quita la jerarquía al llevar el diseño al chip: las cajas desaparecen y quedan las
celdas sueltas. La jerarquía es para las personas.

**En el curso:** el sumador de 3 bits aplanado son 15 celdas (6 XOR, 6 AND, 3 OR) (M07-01); sin `flatten`,
`show` dibuja un nivel y cada instancia es una caja.

**Dónde se rompe:** buscar los semisumadores en el esquema final: que no haya cajas no es un error.

**Lo usas en:** <!--usos:aplanado-->[M07](../M07-buenas-practicas/README.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [01-lab](../M07-buenas-practicas/01-lab-modularidad-y-reutilizacion.md)<!--/usos-->

Relacionado: [jerarquía](#jerarquia) · [Yosys](01-diseno-digital.md#yosys)

<a id="regresion"></a>
### Regresión

**Qué es:** volver a pasar **todas** las pruebas después de un cambio para ver que lo que funcionaba sigue
funcionando. Se lanza antes de tocar nada (para saber que partes de verde) y después de cada cambio pequeño.

**En el curso:** `scripts/probar-curso.sh` (o `make test`) pasa los testbenches de todos los ejercicios
(`OK dado`, `OK solucion`, `OK esqueleto … (falla, como debe)`); `scripts/probar-curso.sh M07` solo los del
módulo. En M07-02, una regresión después de cada paso de la mejora, y un commit por cambio.

**Dónde se rompe:** un cambio «solo de nombres» que rompe un caso: la regresión del paso lo dice; se deshace el
último cambio y se repite. Depende del [código de salida](06-simulacion.md#assert-level).

**Lo usas en:** <!--usos:regresion-->[01-lab](../M01-introduccion-diseno-digital/01-lab-simular-sin-placa.md) · [M07](../M07-buenas-practicas/README.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [01-lab](../M07-buenas-practicas/01-lab-modularidad-y-reutilizacion.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [testbench](01-diseno-digital.md#testbench) · [revisión de código](#revision-de-codigo)

<a id="revision-de-codigo"></a>
### Revisión de código con lista de comprobación

**Qué es:** otra persona lee el cambio con una lista fija de lo que suele romperse en hardware: latch, doble
driver, reloj derivado, lista de sensibilidad, reset, números mágicos, nombres, anchos, estructura y documentación.

**En el curso:** la [lista de comprobación](../M07-buenas-practicas/00-buenas-practicas.md#lista-de-comprobacion)
de M07-00, aplicada al avisador en M07-02: encuentra el latch de `tmp`, el doble driver de `s` y los nombres
opacos. Cada fallo encontrado se escribe primero como caso del testbench (rojo) y después se arregla (verde).

**Dónde se rompe:** revisar solo leyendo: `ghdl --synth` da los mensajes exactos
(`latch infered for net "tmp"`, `multiple assignments for "s"`).

**Lo usas en:** <!--usos:revision-de-codigo-->[M07](../M07-buenas-practicas/README.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [latch](03-combinacional.md#latch) · [doble driver](02-lenguaje-vhdl.md#doble-driver)
