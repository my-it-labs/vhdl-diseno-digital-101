# Glosario 3 — Diseño combinacional

[← Hoja anterior](02-lenguaje-vhdl.md) · [Índice del glosario](README.md) · [Siguiente hoja →](04-secuencial.md)

Cómo se describe un circuito sin memoria: las formas de asignación (condicional, selectiva y el proceso
combinacional), la lista de sensibilidad, el valor por defecto y el latch que aparece sin él, las variables,
el ancho de la aritmética y los bloques típicos (multiplexor, decodificador, display, ROM, comparador,
codificador de prioridad, ALU). Se presentan en M03 y se reutilizan en M04, M05 y M07.

---

<a id="mapa"></a>
## 1. El mapa de familias

✔ = lo usas en el curso · ○ = hermano que no usamos · ✘ = anti-patrón que se ve en un lab.

```text
Formas de describir lógica combinacional
├── Asignaciones concurrentes
│   ├── ✔ Simple:      y <= a and b; ................. M01, M02
│   ├── ✔ Condicional: when … else (con prioridad) ... M03-01 mux4, M03-03
│   └── ✔ Selectiva:   with … select (una tabla) .... M03-01 mux4_sel, M03-02 bcd7, alu4
├── ✔ ROM constante (array indexado) ............... M03-02 hex7
└── ✔ Proceso combinacional: process(all) + if/case  M03-03 comparador4, prioridad4
    └── ○ case? con '-' (VHDL-2008): simula, pero ghdl --synth ignora esas filas

Cómo se evita la memoria sin querer
├── ✔ Valor por defecto al principio del proceso ... M03-03, M05-01
├── ✔ else / others en todas las ramas ............. M03-01, M03-02
└── ✘ Una rama sin asignar → latch ................. M03-01, M03-03, M05-01, M07-02

Lista de sensibilidad de un proceso combinacional
├── ✔ process(all) ................................. M03-03, M05
└── ✘ Lista a mano incompleta: process(a) .......... M03-03, M07-02
```

<a id="comparacion-asignaciones"></a>
### Comparación: qué forma de asignación

| | ✔ `when … else` | ✔ `with … select` | ✔ `process(all)` con `if`/`case` |
|--|--|--|--|
| **Cómo funciona** | Mira las condiciones **en orden**; gana la primera que se cumple | Una fila por valor del selector, todas al mismo nivel | Sentencias en orden dentro del proceso; gana la última asignación |
| **Cuándo se elige** | Decisiones con prioridad (codificador de prioridad) | Tablas: multiplexor, decodificador, ALU | Decisiones anidadas, varias salidas a la vez (comparador) |
| **Qué cuesta** | El último `else` es obligatorio en la práctica | `others` obligatorio | Valor por defecto o asignar en todas las ramas |
| **En el curso** | `mux4`: 6 celdas, tres `$mux` en cadena | `mux4_sel`: 7 celdas, un `$pmux`; `bcd7`: 21 celdas, un `$pmux` | `comparador4`: 7 celdas (`$eq`, `$gt`, `$mux`) |

---

## 2. Los conceptos

<a id="asignacion-condicional"></a>
### Asignación condicional (`when … else`)

**Qué es:** la asignación concurrente que decide con condiciones en orden: `y <= a when c1 else b when c2 else d;`.
Es el «ternario» de VHDL y describe una cadena de multiplexores 2 a 1 con prioridad.

**En el curso:** `mux4.vhd` (M03-01): cada `when` es un comparador (`sel == 2'b00`) y un `$mux` que elige entre
su entrada y lo que queda de la cadena. También `igual <= '1' when a = b else '0';` para pasar de `boolean` a `std_logic`.

**Dónde se rompe:** sin el último `else`, si ninguna condición se cumple la señal conserva su valor:
`latch infered for net "y"`. Dos condiciones que se solapan: gana la primera.

**Lo usas en:** <!--usos:asignacion-condicional-->[00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [01-lab](../M06-simulacion-y-validacion/01-lab-casos-dirigidos-y-exhaustivos.md)<!--/usos-->

Relacionado: [asignación selectiva](#asignacion-selectiva) · [comparación](#comparacion-asignaciones)

<a id="asignacion-selectiva"></a>
### Asignación selectiva (`with … select`)

**Qué es:** la asignación concurrente que es una tabla: un valor por cada valor del selector, todos al mismo
nivel, y `others` para lo que no se ha escrito. Describe un multiplexor de N entradas.

**En el curso:** `mux4_sel.vhd` (un `$pmux`), la tabla de `bcd7.vhd` (una fila por cifra) y el
`with op select` que elige el resultado de la `alu4`.

**Dónde se rompe:** sin `when others`, `error: missing choice(s)`: sobre `std_logic_vector` cada bit tiene 9
valores, así que dos bits no son 4 combinaciones sino 81.

**Lo usas en:** <!--usos:asignacion-selectiva-->[01-lab](../M03-diseno-combinacional/01-lab-multiplexor.md)<!--/usos-->

Relacionado: [multiplexor](#multiplexor) · [std_logic](02-lenguaje-vhdl.md#std-logic)

<a id="proceso-combinacional"></a>
### Proceso combinacional (`process(all)`)

**Qué es:** un `process` sin reloj cuyas salidas dependen solo de lo que lee. Por fuera es una sentencia
concurrente más; por dentro, sus sentencias se leen de arriba abajo y el simulador lo **reevalúa** en cada
cambio de una señal que lee.

**En el curso:** `comparar: process(all)` del `comparador4` (M03-03) con `if a = b … elsif a > b … else`; el
`siguiente: process (all)` de las máquinas de estados (M05).

**Dónde se rompe:** si en algún camino una salida no recibe valor, aparece un [latch](#latch); con una lista a
mano incompleta, la simulación no se parece al circuito.

**Lo usas en:** <!--usos:proceso-combinacional-->[M03](../M03-diseno-combinacional/README.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [03-lab](../M03-diseno-combinacional/03-lab-comparador-con-proceso.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [lista de sensibilidad](#lista-de-sensibilidad) · [valor por defecto](#valor-por-defecto)

<a id="lista-de-sensibilidad"></a>
### Lista de sensibilidad

**Qué es:** las señales entre paréntesis de `process (…)`: las que **despiertan** al proceso cuando cambian.
`process(all)` (VHDL-2008) la calcula el compilador con todo lo que el proceso lee.

**En el curso:** en lo combinacional, siempre `process(all)`. En lo secuencial, `process (clk)` despierta en
los dos flancos y `if rising_edge(clk)` filtra el de subida (M04-00).

**Dónde se rompe:** en M03-03, `process(a)` en el comparador hace fallar un caso en el que solo cambia `b`
(`a=0 b=1: … da igual=1`): el proceso no se despierta. La síntesis **ignora** la lista y fabrica el circuito
bueno, sin avisar: simulación y circuito dejan de coincidir.

**Lo usas en:** <!--usos:lista-de-sensibilidad-->[M03](../M03-diseno-combinacional/README.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [03-lab](../M03-diseno-combinacional/03-lab-comparador-con-proceso.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [01-lab](../M04-diseno-secuencial/01-lab-registro.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md) · [02-lab](../M06-simulacion-y-validacion/02-lab-medir-tiempos.md) · [03-lab](../M06-simulacion-y-validacion/03-lab-testbench-de-un-diseno-ajeno.md) · [M07](../M07-buenas-practicas/README.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [proceso combinacional](#proceso-combinacional) · [flanco de subida](04-secuencial.md#flanco-de-subida)

<a id="valor-por-defecto"></a>
### Valor por defecto

**Qué es:** asignar cada salida al principio del proceso, antes de cualquier `if` o `case`. Como en un
proceso gana la última asignación, las ramas solo escriben la excepción y ninguna salida queda sin valor.

**En el curso:** `igual <= '0'; mayor <= '0'; menor <= '0';` del comparador (M03-03); `tick_ms <= '0';` del
divisor (M04-03); `estado_sig <= estado;` de la cerradura y del detector (M05).

**Dónde se rompe:** quitarlo convierte el proceso en una memoria: en M05-01 la cerradura se olvida de cada
tecla y `ghdl --synth` dice `latch infered for net "estado_sig"`; sin el de `tick_ms`, el tick se queda a 1.

**Lo usas en:** <!--usos:valor-por-defecto-->[M03](../M03-diseno-combinacional/README.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [03-lab](../M03-diseno-combinacional/03-lab-comparador-con-proceso.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md) · [M05](../M05-maquinas-de-estados/README.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [latch](#latch) · [lógica de siguiente estado](05-maquinas-de-estados.md#estado-siguiente)

<a id="latch"></a>
### Latch

**Qué es:** un elemento de memoria **sensible al nivel**, sin reloj. Aparece cuando un proceso
combinacional no asigna una salida en algún camino y la señal tiene que «recordar» su valor anterior.

**En el curso:** GHDL lo rechaza al sintetizar: `error: latch infered for net "igual" (use --latches)`.
Sale en el `mux4` sin último `else`, en `prioridad4` sin valores por defecto (`idx` y `valido`), en el
registro sin `rising_edge` (M04-01), en `estado_sig` de la cerradura (M05-01) y en `tmp` del avisador (M07-02).

**Dónde se rompe:** la simulación puede no verlo: solo una secuencia de entradas concreta lo destapa (en
M03-03, el testbench pasa y en la placa lucen dos salidas a la vez). El arreglo no es `--latches`, es asignar
en todas las ramas.

**Lo usas en:** <!--usos:latch-->[M03](../M03-diseno-combinacional/README.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [01-lab](../M03-diseno-combinacional/01-lab-multiplexor.md) · [03-lab](../M03-diseno-combinacional/03-lab-comparador-con-proceso.md) · [M04](../M04-diseno-secuencial/README.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [01-lab](../M04-diseno-secuencial/01-lab-registro.md) · [M05](../M05-maquinas-de-estados/README.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md) · [M07](../M07-buenas-practicas/README.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [valor por defecto](#valor-por-defecto) · [flip-flop D](04-secuencial.md#flip-flop-d)

<a id="variable"></a>
### Variable

**Qué es:** un valor declarado dentro de un proceso que cambia **en el momento** (`:=`): en la línea
siguiente ya vale lo nuevo. No es un cable: no se ve fuera del proceso ni en Surfer.

**En el curso:** `variable t : unsigned(4 downto 0);` y `t := resize(a, 5) + resize(b, 5);` en M03-00; en los
testbenches, las variables de los bucles y del modelo (`subida := now;` en M04-03 y M06-02, `izq`/`der` en la
demo de De Morgan).

**Dónde se rompe:** esperar verla en las ondas; o usar una señal donde se quería el valor nuevo en la línea
siguiente (una señal cambia al terminar el proceso).

**Lo usas en:** <!--usos:variable-->[M02](../M02-introduccion-vhdl/README.md) · [00-his](../M02-introduccion-vhdl/00-historia-y-conceptos.md) · [03-tip](../M02-introduccion-vhdl/03-tipos-de-datos.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [01-lab](../M06-simulacion-y-validacion/01-lab-casos-dirigidos-y-exhaustivos.md) · [03-lab](../M06-simulacion-y-validacion/03-lab-testbench-de-un-diseno-ajeno.md)<!--/usos-->

Relacionado: [señal interna](02-lenguaje-vhdl.md#senal-interna) · [¿señal o variable?](README.md#preguntas-frecuentes)

<a id="multiplexor"></a>
### Multiplexor

**Qué es:** un conmutador de cables: varias entradas de datos, un selector y una salida por la que pasa la
entrada que dice el selector. Casi todo bloque combinacional es, en el fondo, multiplexores y comparadores.

**En el curso:** el multiplexor 4 a 1 de 4 bits de M03-01 (`a`, `b`, `c`, `d`, `sel` de 2 bits, `y`), escrito
con `when … else` (`mux4.vhd`) y con `with … select` (`mux4_sel.vhd`) y probado con el mismo testbench.

**Dónde se rompe:** condiciones solapadas en la versión `when … else`, o falta `others` en la selectiva.

**Lo usas en:** <!--usos:multiplexor-->[00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md) · [02-lab](../M01-introduccion-diseno-digital/02-lab-puertas-y-tablas-de-verdad.md) · [M03](../M03-diseno-combinacional/README.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [01-lab](../M03-diseno-combinacional/01-lab-multiplexor.md) · [02-lab](../M03-diseno-combinacional/02-lab-decodificador-7-segmentos.md) · [03-lab](../M03-diseno-combinacional/03-lab-comparador-con-proceso.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [01-lab](../M04-diseno-secuencial/01-lab-registro.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [comparación de asignaciones](#comparacion-asignaciones) · [ALU](#alu)

<a id="decodificador"></a>
### Decodificador

**Qué es:** un bloque que traduce un código a otro: por ejemplo, una cifra BCD a los 7 segmentos que se
encienden. Un decodificador **es** un multiplexor de constantes.

**En el curso:** `bcd7.vhd` (M03-02), con `with d select` y 16 casos en el testbench (0 a 9 y de 10 a 15
apagado); `hex7.vhd` en «Constrúyelo tú», hecho con una [ROM constante](#rom-constante).

**Dónde se rompe:** un bit mal en una fila: `cifra 9: se esperaba seg=0000100, pero el circuito da seg=0001100`,
y en la placa «parece bien».

**Lo usas en:** <!--usos:decodificador-->[00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md) · [M03](../M03-diseno-combinacional/README.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [02-lab](../M03-diseno-combinacional/02-lab-decodificador-7-segmentos.md)<!--/usos-->

Relacionado: [display de 7 segmentos](#display-7-segmentos)

<a id="display-7-segmentos"></a>
### Display de 7 segmentos

**Qué es:** siete LEDs en forma de 8 (`a` a `g`) que forman una cifra.

**En el curso:** el display de M03-02 es **activo a nivel bajo** (`'0'` enciende) y el orden es `seg(6) = a`, …,
`seg(0) = g`: el 9 es `0000100`. La placa virtual lo dibuja.

**Dónde se rompe:** escribir la tabla en activo alto (todo sale «en negativo») o con el orden de bits
cambiado (`seg(0)` como `a`).

**Lo usas en:** <!--usos:display-7-segmentos-->[03-tip](../M02-introduccion-vhdl/03-tipos-de-datos.md) · [M03](../M03-diseno-combinacional/README.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [01-lab](../M03-diseno-combinacional/01-lab-multiplexor.md) · [02-lab](../M03-diseno-combinacional/02-lab-decodificador-7-segmentos.md) · [02-lab](../M04-diseno-secuencial/02-lab-contador.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md)<!--/usos-->

Relacionado: [decodificador](#decodificador)

<a id="rom-constante"></a>
### ROM constante

**Qué es:** un `array` declarado como `constant` e indexado por un número: una tabla de solo lectura.

**En el curso:** `ROM_7SEG` de `tipos_tb.vhd` (M02-03, 4 filas) y la tabla de 16 filas de `hex7.vhd`
(M03-02), leída con `ROM_7SEG(to_integer(unsigned(d)))`. La síntesis la reconoce:
`found ROM "n5", width: 7 bits, depth: 16`.

**Dónde se rompe:** una fila de más o de menos: `error: incorrect number of elements`; sin `numeric_std`,
`no declaration for "to_integer"`.

**Lo usas en:** <!--usos:rom-constante-->[M02](../M02-introduccion-vhdl/README.md) · [03-tip](../M02-introduccion-vhdl/03-tipos-de-datos.md) · [M03](../M03-diseno-combinacional/README.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [02-lab](../M03-diseno-combinacional/02-lab-decodificador-7-segmentos.md)<!--/usos-->

Relacionado: [tipado fuerte y conversiones](02-lenguaje-vhdl.md#tipado-fuerte)

<a id="comparador"></a>
### Comparador

**Qué es:** el bloque que dice si `a` es igual, mayor o menor que `b`.

**En el curso:** `comparador4` (M03-03), con `process(all)` y salidas `igual`, `mayor` y `menor`: 7 celdas
(`$eq`, `$gt`, `$mux`); en M06-01 escribes su testbench con 8 dirigidos y 256 exhaustivos (264 casos).

**Dónde se rompe:** sin valores por defecto, latch; con `process(a)`, falla cuando solo cambia `b`; antes del
primer caso, `NUMERIC_STD.">": metavalue detected, returning FALSE` si las entradas del testbench valen `'U'`.

**Lo usas en:** <!--usos:comparador-->[M03](../M03-diseno-combinacional/README.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [01-lab](../M03-diseno-combinacional/01-lab-multiplexor.md) · [03-lab](../M03-diseno-combinacional/03-lab-comparador-con-proceso.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md) · [M06](../M06-simulacion-y-validacion/README.md) · [00-sim](../M06-simulacion-y-validacion/00-simulacion-y-testbench.md) · [01-lab](../M06-simulacion-y-validacion/01-lab-casos-dirigidos-y-exhaustivos.md) · [02-lab](../M06-simulacion-y-validacion/02-lab-medir-tiempos.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [proceso combinacional](#proceso-combinacional)

<a id="codificador-de-prioridad"></a>
### Codificador de prioridad

**Qué es:** dice cuál es la entrada activa **más alta** de varias peticiones, y si hay alguna. La prioridad de
`if/elsif` (la primera condición que se cumple gana) es justo lo que hace falta.

**En el curso:** `prioridad4` en «Constrúyelo tú» de M03-03: `r` de 4 bits, salidas `idx` y `valido`; con el
diseño completo, `prioridad4: 16 casos OK`.

**Dónde se rompe:** sin valores por defecto, `latch infered for net "idx"` y `"valido"`; con `case?` y `'-'`
la simulación pasa, pero `ghdl --synth` avisa `choice with meta-value is ignored`.

**Lo usas en:** <!--usos:codificador-de-prioridad-->[M03](../M03-diseno-combinacional/README.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [03-lab](../M03-diseno-combinacional/03-lab-comparador-con-proceso.md)<!--/usos-->

Relacionado: [asignación condicional](#asignacion-condicional)

<a id="alu"></a>
### ALU (unidad aritmético-lógica)

**Qué es:** el bloque que calcula varias operaciones y elige una con un código de operación: un multiplexor de
operaciones.

**En el curso:** `alu4` en «Constrúyelo tú» de M03-01: señales internas para cada resultado y un
`with op select`; su testbench tiene 11 casos, con `15 + 1 = 16` y `3 - 5 = 30`.

**Dónde se rompe:** sumar sin ampliar antes: `15 + 1 (op=00): se esperaba y=16 (10000), pero el circuito da y=0 (00000)`.

**Lo usas en:** <!--usos:alu-->[M03](../M03-diseno-combinacional/README.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [01-lab](../M03-diseno-combinacional/01-lab-multiplexor.md) · [01-lab](../M06-simulacion-y-validacion/01-lab-casos-dirigidos-y-exhaustivos.md)<!--/usos-->

Relacionado: [ancho y resize](#ancho-y-resize) · [multiplexor](#multiplexor)

<a id="ancho-y-resize"></a>
### Ancho del resultado y `resize`

**Qué es:** en `numeric_std`, `a + b` tiene el ancho del operando más ancho: dos `unsigned` de 4 bits dan 4
bits y el acarreo se pierde. Para no perderlo se amplía **cada operando antes** de operar.

**En el curso:** `y <= resize(a, 5) + resize(b, 5);` en la ALU de M03-01; `'0' & a` es otra forma de ampliar.

**Cómo funciona por dentro:** `15 + 1` en 4 bits es `1111 + 0001 = 1 0000`, y el 1 de la izquierda no cabe:
queda `0000`. Con 5 bits, `01111 + 00001 = 10000` = 16. `resize(a + b, 5)` llega tarde: amplía un 0 que ya
perdió el acarreo.

**Dónde se rompe:** asignar 4 bits a una señal de 5 compila pero para la simulación
(`bound check failure at ancho.vhd:9`).

**Lo usas en:** <!--usos:ancho-y-resize-->[M03](../M03-diseno-combinacional/README.md) · [01-lab](../M03-diseno-combinacional/01-lab-multiplexor.md)<!--/usos-->

Relacionado: [unsigned y signed](02-lenguaje-vhdl.md#unsigned-signed) · [desbordamiento](04-secuencial.md#desbordamiento)
