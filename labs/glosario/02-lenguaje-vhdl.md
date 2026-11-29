# Glosario 2 — El lenguaje VHDL

[← Hoja anterior](01-diseno-digital.md) · [Índice del glosario](README.md) · [Siguiente hoja →](03-combinacional.md)

Las piezas del lenguaje: qué es un lenguaje de descripción hardware, la entity y la architecture, las
señales internas y la concurrencia, los drivers, los tipos (`std_logic`, `unsigned`/`signed`, enteros con
rango) y la diferencia entre simular y sintetizar. Se presentan en M02 y se usan en todo el curso.

---

<a id="mapa"></a>
## 1. El mapa de familias

✔ = lo usas en el curso · ○ = hermano que no usamos · ✘ = anti-patrón que se ve en un lab.

```text
Lenguajes de descripción hardware
├── ✔ VHDL (IEEE 1076), revisión 2008 (--std=08) ..... M01 a M07
├── ○ Verilog (lo que escribe ghdl --synth --out=verilog; se lee, no se escribe)
└── ○ SystemVerilog (Verilog ampliado, muy usado en verificación de chips)

Tipos de una señal
├── Bits de cable
│   ├── ✔ std_logic (9 valores, resuelto) ........... M01 a M07
│   └── ✔ std_logic_vector (un bus; no es un número)  M01 a M07
├── Números (ieee.numeric_std)
│   ├── ✔ unsigned / signed ......................... M02-03, M03, M04
│   └── ✔ integer / natural con range ............... M02-03, M04
├── ✔ boolean (lo que devuelve una comparación) ...... M02-03, M03
├── ✔ Tipo enumerado (estados) ...................... M02-03, M05
└── ✔ array y record (ROM constante, campos) ........ M02-03, M03-02

Quién escribe una señal
├── ✔ Un solo driver ................................ todo el curso
└── ✘ Dos drivers: 'X' al simular, multiple assignments al sintetizar · M02-02, M07-02
```

<a id="comparacion-hdl"></a>
### Comparación: VHDL o Verilog

| | ✔ VHDL | ○ Verilog |
|--|--|--|
| **Cómo funciona** | Verboso, tipado fuerte: no mezcla tipos sin una conversión explícita | Compacto, tipado débil: convierte por su cuenta |
| **Cuándo se elige** | Europa, defensa, aeroespacial, industria | EE. UU., diseño de chips (ASIC) |
| **Qué cuesta** | Escribir más | Errores que el compilador no ve |
| **En el curso** | Todos los diseños y testbenches | La netlist de `ghdl --synth` (`assign n2_o = a ^ b;`) |

---

## 2. Los conceptos

<a id="hdl"></a>
### Lenguaje de descripción hardware (VHDL)

**Qué es:** un lenguaje para **describir** un circuito (documentarlo, simularlo y sintetizarlo), no para
programar un procesador. VHDL nació en los 80 del programa VHSIC del Departamento de Defensa de EE. UU.

**En el curso:** el aviso de todos los módulos: `y <= a and b;` no se ejecuta una vez, es un cable conectado
para siempre a una puerta AND. La netlist que saca `ghdl --synth` está en Verilog, el otro lenguaje del sector.

**Dónde se rompe:** leer VHDL como un programa: esperar que las líneas se ejecuten en orden, que una señal
cambie en cuanto se asigna o que un bucle «se repita».

**Lo usas en:** <!--usos:hdl-->[00-his](../M02-introduccion-vhdl/00-historia-y-conceptos.md)<!--/usos-->

Relacionado: [comparación con Verilog](#comparacion-hdl) · [asignación concurrente](#asignacion-concurrente)

<a id="vhdl-2008"></a>
### VHDL-2008

**Qué es:** la revisión del estándar IEEE 1076 que usa el curso. Aporta, entre otras cosas, leer las salidas
desde dentro de la architecture, `to_string`, `std.env.finish`, `process(all)` y `case?`.

**En el curso:** todos los comandos llevan `--std=08`. En M02-01 se ve la diferencia: con VHDL-93, leer la
salida `cout` dentro de la architecture está prohibido; con 2008 se puede.

**Dónde se rompe:** analizar un fichero con `case?` sin `--std=08` da
`character '?' can only be used in strings or comments` (M03-03). La opción va en **todos** los comandos.

**Lo usas en:** <!--usos:vhdl-2008-->[01-lab](../M01-introduccion-diseno-digital/01-lab-simular-sin-placa.md) · [00-his](../M02-introduccion-vhdl/00-historia-y-conceptos.md) · [01-lab](../M02-introduccion-vhdl/01-lab-entity-y-architecture.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [03-lab](../M03-diseno-combinacional/03-lab-comparador-con-proceso.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md) · [01-lab](../M06-simulacion-y-validacion/01-lab-casos-dirigidos-y-exhaustivos.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [lista de sensibilidad](03-combinacional.md#lista-de-sensibilidad)

<a id="entity"></a>
### Entity

**Qué es:** la caja vista desde fuera: su nombre y sus patillas (`port`), cada una con su **modo** (`in`,
`out`) y su **tipo**. Es el contrato del diseño.

**En el curso:** `entity semisumador is port (a, b : in std_logic; s, cout : out std_logic);` en M02-01;
el testbench la coloca con `dut: entity work.semisumador port map (…)`. La síntesis convierte sus puertos en
`input a`, `output s`…

**Dónde se rompe:** escribir una entrada (`port "a" can't be assigned`), un `end entity` con otro nombre, o
el `;` de más en la última patilla. Una lista con comas comparte tipo: `a, b, cin : in std_logic_vector(2 downto 0)`
hace de `cin` un vector (`no function declarations for operator "xor"`, M02-02).

**Lo usas en:** <!--usos:entity-->[02-lab](../M01-introduccion-diseno-digital/02-lab-puertas-y-tablas-de-verdad.md) · [03-lab](../M01-introduccion-diseno-digital/03-lab-simplificar-funciones.md) · [M02](../M02-introduccion-vhdl/README.md) · [00-his](../M02-introduccion-vhdl/00-historia-y-conceptos.md) · [01-lab](../M02-introduccion-vhdl/01-lab-entity-y-architecture.md) · [02-lab](../M02-introduccion-vhdl/02-lab-senales-internas.md)<!--/usos-->

Relacionado: [architecture](#architecture) · [instancia](07-buenas-practicas.md#instancia)

<a id="architecture"></a>
### Architecture

**Qué es:** lo de dentro de una entity. Entre `is` y `begin`, las declaraciones (señales, constantes,
tipos); entre `begin` y `end`, las sentencias concurrentes. Puede haber varias por entity, cada una con nombre.

**En el curso:** `architecture rtl of semisumador` (lo sintetizable) y `architecture sim of …_tb` (los
testbenches). En el reto de M02-01, dos architectures de la misma entity y `entity work.semisumador(arq)`
para elegir una.

**Dónde se rompe:** declarar una `signal` después de `begin`: `unexpected token 'signal' in a concurrent
statement list`. Con varias architectures, `work` usa la última analizada si no eliges.

**Lo usas en:** <!--usos:architecture-->[02-lab](../M01-introduccion-diseno-digital/02-lab-puertas-y-tablas-de-verdad.md) · [03-lab](../M01-introduccion-diseno-digital/03-lab-simplificar-funciones.md) · [M02](../M02-introduccion-vhdl/README.md) · [00-his](../M02-introduccion-vhdl/00-historia-y-conceptos.md) · [01-lab](../M02-introduccion-vhdl/01-lab-entity-y-architecture.md) · [02-lab](../M02-introduccion-vhdl/02-lab-senales-internas.md) · [03-tip](../M02-introduccion-vhdl/03-tipos-de-datos.md)<!--/usos-->

Relacionado: [entity](#entity) · [señal interna](#senal-interna)

<a id="senal-interna"></a>
### Señal interna

**Qué es:** un cable con nombre dentro de la architecture, sin modo: une la salida de una puerta con la
entrada de otra. Tiene un valor en cada instante.

**En el curso:** `s1`, `c1` y `c2` del sumador completo (M02-02): `s1 <= a xor b;` y `s <= s1 xor cin;`. La
síntesis da las mismas **5 celdas** (dos `$xor`, dos `$and`, un `$or`) con o sin `s1`: no añade hardware,
añade legibilidad y un cable que mirar en Surfer.

**Dónde se rompe:** una señal que nadie escribe vale `U`; una escrita en dos sitios es un
[doble driver](#doble-driver).

**Lo usas en:** <!--usos:senal-interna-->[M02](../M02-introduccion-vhdl/README.md) · [00-his](../M02-introduccion-vhdl/00-historia-y-conceptos.md) · [01-lab](../M02-introduccion-vhdl/01-lab-entity-y-architecture.md) · [02-lab](../M02-introduccion-vhdl/02-lab-senales-internas.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [01-lab](../M03-diseno-combinacional/01-lab-multiplexor.md) · [01-lab](../M04-diseno-secuencial/01-lab-registro.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md) · [01-lab](../M07-buenas-practicas/01-lab-modularidad-y-reutilizacion.md)<!--/usos-->

Relacionado: [variable](03-combinacional.md#variable) · [¿señal o variable?](README.md#preguntas-frecuentes)

<a id="asignacion-concurrente"></a>
### Asignación concurrente (concurrencia)

**Qué es:** una sentencia de la architecture, fuera de cualquier proceso. Es un trozo de circuito **siempre
activo**: se recalcula cada vez que cambia algo de lo que lee. Todas funcionan a la vez; el orden en que se
escriben no importa.

**En el curso:** el experimento de M02-02: el sumador completo con sus líneas al revés sigue dando
`sumador_completo: 8 casos OK`. Sus tres formas (simple, condicional, selectiva) están en la
[hoja de combinacional](03-combinacional.md#comparacion-asignaciones).

**Dónde se rompe:** pensar «primero calculo `s`, luego `cout`»: son dos puertas que existen a la vez.

**Lo usas en:** <!--usos:asignacion-concurrente-->[02-lab](../M01-introduccion-diseno-digital/02-lab-puertas-y-tablas-de-verdad.md) · [M02](../M02-introduccion-vhdl/README.md) · [00-his](../M02-introduccion-vhdl/00-historia-y-conceptos.md) · [01-lab](../M02-introduccion-vhdl/01-lab-entity-y-architecture.md) · [02-lab](../M02-introduccion-vhdl/02-lab-senales-internas.md) · [M03](../M03-diseno-combinacional/README.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [01-lab](../M03-diseno-combinacional/01-lab-multiplexor.md) · [02-lab](../M03-diseno-combinacional/02-lab-decodificador-7-segmentos.md) · [01-lab](../M04-diseno-secuencial/01-lab-registro.md) · [02-lab](../M04-diseno-secuencial/02-lab-contador.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md) · [00-sim](../M06-simulacion-y-validacion/00-simulacion-y-testbench.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [proceso combinacional](03-combinacional.md#proceso-combinacional)

<a id="doble-driver"></a>
### Driver y doble driver

**Qué es:** cada sentencia que escribe una señal es un **driver**. Una señal con dos drivers son dos salidas
conectadas al mismo cable: en un diseño, casi siempre un error.

**En el curso:** en M02-02, `cout` escrito dos veces da `cout=X` solo en `0 + 1 + 1` y `1 + 0 + 1` (cuando un
driver dice `'1'` y el otro `'0'`), y `ghdl --synth` lo para siempre: `multiple assignments for "cout"`. En
M07-02, `s` del avisador se escribe en un proceso y en `s <= tmp and e`.

**Dónde se rompe:** el testbench solo lo ve en los casos en que los dos drivers discrepan; la síntesis, siempre.
Arreglo: una señal, un solo sitio que la escribe.

**Lo usas en:** <!--usos:doble-driver-->[M02](../M02-introduccion-vhdl/README.md) · [03-tip](../M02-introduccion-vhdl/03-tipos-de-datos.md) · [M07](../M07-buenas-practicas/README.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [tipo resuelto](#tipo-resuelto) · [lista de comprobación](07-buenas-practicas.md#revision-de-codigo)

<a id="tipo-resuelto"></a>
### Tipo resuelto

**Qué es:** un tipo que admite varios drivers y los combina con una tabla de resolución para decidir el valor
final. `std_logic` lo es; por eso GHDL analiza y elabora un doble driver sin quejarse.

**En el curso:** `tipos_tb.vhd` (M02-03) escribe dos señales con dos drivers cada una.

**Cómo funciona por dentro:** `choque <= '0'` y `choque <= '1'` dan `choque = X` (dos salidas en
cortocircuito); `bus_z <= 'Z'` y `bus_z <= '1'` dan `bus_z = 1` (una salida suelta no molesta). Así funcionan
los buses compartidos con `'Z'`.

**Dónde se rompe:** que analice no quiere decir que sea correcto: la síntesis rechaza el doble driver
(`multiple assignments`).

**Lo usas en:** <!--usos:tipo-resuelto-->[02-lab](../M02-introduccion-vhdl/02-lab-senales-internas.md) · [03-tip](../M02-introduccion-vhdl/03-tipos-de-datos.md)<!--/usos-->

Relacionado: [doble driver](#doble-driver) · [std_logic](#std-logic)

<a id="std-logic"></a>
### `std_logic` (los 9 valores)

**Qué es:** el bit de cable de VHDL (de `ieee.std_logic_1164`). Tiene nueve valores para que la simulación
avise de cosas que en un circuito real serían un 0 o un 1 al azar.

**En el curso:** `tipos_tb.vhd` los recorre: `'U'` sin inicializar, `'X'` conflicto, `'0'`, `'1'`, `'Z'` alta
impedancia, `'W'`, `'L'`, `'H'` débiles y `'-'` «no importa». Los que verás: `U` en una salida sin asignar
(`y_nand=U`) y `X` en un doble driver.

**Dónde se rompe:** dos bits no son 4 combinaciones sino 81, y por eso un `with … select` necesita `others`
(`missing choice(s)`). Y `not 'U'` es `'U'`: un reloj sin valor inicial no oscila (M04-01).

**Lo usas en:** <!--usos:std-logic-->[00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md) · [M02](../M02-introduccion-vhdl/README.md) · [01-lab](../M02-introduccion-vhdl/01-lab-entity-y-architecture.md) · [03-tip](../M02-introduccion-vhdl/03-tipos-de-datos.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [01-lab](../M03-diseno-combinacional/01-lab-multiplexor.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md)<!--/usos-->

Relacionado: [tipo resuelto](#tipo-resuelto) · [bit y bus](01-diseno-digital.md#bit-y-bus)

<a id="unsigned-signed"></a>
### `unsigned` y `signed`

**Qué es:** vectores de bits que **sí** son números (de `ieee.numeric_std`): con ellos se suma y se compara.
`unsigned` sin signo; `signed` en complemento a 2.

**En el curso:** `"1111"` es 15 como `unsigned` y -1 como `signed` (M02-03): los bits no cambian, cambia
quién los interpreta, igual que elegir **Unsigned** o **Signed** en Surfer. El contador de M04-02 es un
`unsigned(3 downto 0)`.

**Cómo funciona por dentro:** `to_integer(unsigned("0110"))` da 6; `std_logic_vector(to_unsigned(5, 4))` da
`0101`; `std_logic_vector(to_signed(-3, 4))` da `1101`. `unsigned(…)` solo cambia la etiqueta; `to_integer` y
`to_unsigned` calculan.

**Dónde se rompe:** sin `use ieee.numeric_std.all;`, `no declaration for "unsigned"` (y para `to_integer`,
`to_unsigned`…). Sumar sin ampliar pierde el acarreo: ver [ancho y resize](03-combinacional.md#ancho-y-resize).

**Lo usas en:** <!--usos:unsigned-signed-->[03-tip](../M02-introduccion-vhdl/03-tipos-de-datos.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [02-lab](../M03-diseno-combinacional/02-lab-decodificador-7-segmentos.md) · [03-lab](../M03-diseno-combinacional/03-lab-comparador-con-proceso.md) · [01-lab](../M06-simulacion-y-validacion/01-lab-casos-dirigidos-y-exhaustivos.md)<!--/usos-->

Relacionado: [tipado fuerte](#tipado-fuerte) · [desbordamiento](04-secuencial.md#desbordamiento)

<a id="tipado-fuerte"></a>
### Tipado fuerte y conversiones

**Qué es:** VHDL no mezcla tipos ni los convierte por su cuenta: cada señal tiene un tipo y pasar de uno a
otro es una conversión **explícita**.

**En el curso:** los caminos de M02-03:
`std_logic_vector → unsigned(…) → to_integer(…) → integer` y
`integer → to_unsigned(n, bits) → std_logic_vector(…)`. Para usar un bus como índice de una ROM:
`ROM_7SEG(to_integer(unsigned(dir)))`.

**Dónde se rompe:** mezclar un bit con un vector no analiza (`no function declarations for operator "xor"`).
Una comparación devuelve `boolean`, no `'1'`: `igual <= (a = b);` no vale; se escribe
`igual <= '1' when a = b else '0';`.

**Lo usas en:** <!--usos:tipado-fuerte-->[M02](../M02-introduccion-vhdl/README.md) · [00-his](../M02-introduccion-vhdl/00-historia-y-conceptos.md) · [03-tip](../M02-introduccion-vhdl/03-tipos-de-datos.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [01-lab](../M06-simulacion-y-validacion/01-lab-casos-dirigidos-y-exhaustivos.md)<!--/usos-->

Relacionado: [unsigned y signed](#unsigned-signed)

<a id="entero-con-rango"></a>
### Entero con rango (`integer range`, `natural`)

**Qué es:** un `integer` es un entero de 32 bits con signo (hasta 2 147 483 647). Con `range` se limita: el
simulador vigila que no se salga y la síntesis sabe cuántos bits bastan. `natural` es un `integer` de 0 en adelante.

**En el curso:** `subtype digito_t is integer range 0 to 9` (M02-03); `natural range 0 to 15` en el
contador de M04-02; el divisor `div` del intermitente (M04-03).

**Cómo funciona por dentro:** en M04-02, el contador con `unsigned(3 downto 0)` sintetiza `$add_4` y
`$sdffe_4`; con un `integer` sin `range`, `$add_32` y `$sdffe_32`: 28 flip-flops que no sirven para nada.

**Dónde se rompe:** salirse del rango para la simulación (`bound check failure`); un entero con rango no
desborda solo como un `unsigned`: hay que escribir la vuelta a 0.

**Lo usas en:** <!--usos:entero-con-rango-->[M02](../M02-introduccion-vhdl/README.md) · [03-tip](../M02-introduccion-vhdl/03-tipos-de-datos.md) · [00-sim](../M06-simulacion-y-validacion/00-simulacion-y-testbench.md) · [02-lab](../M06-simulacion-y-validacion/02-lab-medir-tiempos.md)<!--/usos-->

Relacionado: [desbordamiento](04-secuencial.md#desbordamiento) · [tipo enumerado](05-maquinas-de-estados.md#tipo-enumerado)

<a id="sintesis"></a>
### Síntesis

**Qué es:** convertir la descripción VHDL en un circuito de puertas y flip-flops. Todo lo sintetizable se
puede simular, pero no al revés: `wait for`, `report`, `assert` y `std.env.finish` solo existen en el simulador.

**En el curso:** `ghdl --synth --std=08 --workdir=build --out=verilog <entidad>` da la netlist y Yosys la
cuenta y la dibuja. Pedir la síntesis del testbench falla en la primera espera:
`wait statement not allowed for synthesis` (M02-00).

**Dónde se rompe:** la síntesis mira el código, no la lista de sensibilidad: lo simulado y lo fabricado pueden
no coincidir (M03-03). Avisa de lo que la simulación puede no ver: `latch infered for net "…"` y
`multiple assignments for "…"`.

**Lo usas en:** <!--usos:sintesis-->[M01](../M01-introduccion-diseno-digital/README.md) · [00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md) · [02-lab](../M01-introduccion-diseno-digital/02-lab-puertas-y-tablas-de-verdad.md) · [03-lab](../M01-introduccion-diseno-digital/03-lab-simplificar-funciones.md) · [M02](../M02-introduccion-vhdl/README.md) · [01-lab](../M02-introduccion-vhdl/01-lab-entity-y-architecture.md) · [02-lab](../M02-introduccion-vhdl/02-lab-senales-internas.md) · [03-tip](../M02-introduccion-vhdl/03-tipos-de-datos.md) · [M03](../M03-diseno-combinacional/README.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [01-lab](../M03-diseno-combinacional/01-lab-multiplexor.md) · [02-lab](../M03-diseno-combinacional/02-lab-decodificador-7-segmentos.md) · [03-lab](../M03-diseno-combinacional/03-lab-comparador-con-proceso.md) · [M04](../M04-diseno-secuencial/README.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [01-lab](../M04-diseno-secuencial/01-lab-registro.md) · [02-lab](../M04-diseno-secuencial/02-lab-contador.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md) · [03-lab](../M06-simulacion-y-validacion/03-lab-testbench-de-un-diseno-ajeno.md) · [M07](../M07-buenas-practicas/README.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [01-lab](../M07-buenas-practicas/01-lab-modularidad-y-reutilizacion.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [Yosys](01-diseno-digital.md#yosys) · [latch](03-combinacional.md#latch)
