# Glosario 1 — Diseño digital y herramientas del curso

[Índice del glosario](README.md) · [Siguiente hoja →](02-lenguaje-vhdl.md)

La base que hay debajo de todo VHDL (sistema digital, bits y buses, álgebra de Boole, puertas, tablas de
verdad, simplificación) y las herramientas con las que se trabaja todo el curso: GHDL y su flujo de tres
fases, la librería `work`, el testbench, Surfer, Yosys y la placa virtual. Se presentan en M01 y se usan en
todos los módulos.

---

<a id="mapa"></a>
## 1. El mapa de familias

✔ = lo usas en el curso · ○ = hermano que no usamos, para que sepas que existe y cuándo se elige.

```text
Simuladores de VHDL
├── ✔ GHDL 4.1.0 (libre, línea de comandos) ........ M01 a M07
├── ○ ModelSim / Questa (Siemens; comerciales, VHDL y Verilog mezclados)
├── ○ Vivado xsim (AMD/Xilinx; viene con Vivado, para sus FPGA)
└── ○ nvc (libre, línea de comandos, como GHDL)

Visores de ondas
├── ✔ Surfer (extensión de VS Code; lee build/wave.ghw) . M01 a M07
└── ○ GTKWave (el clásico de escritorio; lee .ghw y .vcd)

Del VHDL al circuito (síntesis)
├── ✔ ghdl --synth + Yosys (netlist, celdas, esquema SVG) M01 a M07
└── ○ Vivado, Quartus… (síntesis para una FPGA concreta, con análisis de tiempos)

Jugar con el diseño simulado
└── ✔ Placa virtual (cocotb + GHDL, puerto 8080) ........ M01 a M07

Simplificar una función lógica
├── ✔ Leyes del álgebra de Boole ...................... M01-00, M01-03
├── ✔ Mapa de Karnaugh (a mano, hasta 4 variables) ..... M01-03
└── ○ Quine-McCluskey, ESPRESSO, ABC (lo que hacen las herramientas de síntesis)
```

<a id="comparacion-simuladores"></a>
### Comparación: qué simulador

| | ✔ GHDL | ○ ModelSim / Questa | ○ Vivado xsim | ○ nvc |
|--|--|--|--|--|
| **Cómo funciona** | Compila el VHDL y lo ejecuta: `ghdl -a`, `-e`, `-r` | Entorno gráfico y de comandos; simula VHDL y Verilog juntos | Integrado en el flujo de Vivado | Compila el VHDL a código nativo, comandos parecidos a GHDL |
| **Cuándo se elige** | Aprender, integración continua, proyectos solo VHDL | Empresas con licencia, diseños mixtos | Proyectos con FPGA de AMD/Xilinx | Proyectos libres que buscan velocidad de simulación |
| **Qué cuesta** | Nada; sin interfaz gráfica (las ondas, en otro visor) | Licencia | Instalar Vivado (varios GB) | Nada; menos extendido |
| **En el curso** | `puerta_and: 4 casos OK` en M01-01; el mismo flujo hasta M07 | — | — | — |

<a id="comparacion-visores"></a>
### Comparación: qué visor de ondas

| | ✔ Surfer | ○ GTKWave |
|--|--|--|
| **Cómo funciona** | Extensión de VS Code: se abre al hacer clic en `wave.ghw` | Aplicación de escritorio |
| **Cuándo se elige** | En el Codespace, que no tiene escritorio | En tu equipo, con un `wave.ghw` descargado |
| **Qué cuesta** | Nada | Instalarlo en local |
| **En el curso** | Todos los labs: `a`, `b`, `y` del M01-01, `estado` por su nombre en M05-01 | — |

---

## 2. Los conceptos

<a id="sistema-digital"></a>
### Sistema digital

**Qué es:** un circuito que representa la información con un número finito de valores; en la práctica,
dos: 0 y 1. Cada nivel es un **rango** de tensión, no un valor exacto, y por eso el ruido no cambia nada
mientras no cruce el umbral.

**En el curso:** el dibujo de M01-00 con la lógica de 3,3 V: de 2,0 V a 3,3 V es un 1, de 0 V a 0,8 V es
un 0 y entre medias está la zona prohibida.

**Dónde se rompe:** en simulación no hay tensiones; lo que se parece a «ni 0 ni 1» son los valores
`'U'` y `'X'` de [`std_logic`](02-lenguaje-vhdl.md#std-logic).

**Lo usas en:** <!--usos:sistema-digital-->[M01](../M01-introduccion-diseno-digital/README.md) · [00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md)<!--/usos-->

Relacionado: [bit y bus](#bit-y-bus) · [combinacional y secuencial](#combinacional-secuencial)

<a id="bit-y-bus"></a>
### Bit y bus

**Qué es:** un **bit** es un 0 o un 1; un **bus** es un grupo de cables que se leen juntos como un
número. Con `n` bits hay `2^n` combinaciones.

**En el curso:** un bit es un `std_logic` y un bus un `std_logic_vector`: 4 bits son 16 combinaciones (un
dígito hexadecimal) y 8 bits, 256. `std_logic_vector(7 downto 0)` numera del 7 (el de más peso) al 0.

**Dónde se rompe:** un `std_logic_vector` es solo un montón de bits, no un número: para sumar hace falta
[`unsigned` o `signed`](02-lenguaje-vhdl.md#unsigned-signed).

**Lo usas en:** <!--usos:bit-y-bus-->[M01](../M01-introduccion-diseno-digital/README.md) · [00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md) · [M02](../M02-introduccion-vhdl/README.md) · [03-tip](../M02-introduccion-vhdl/03-tipos-de-datos.md)<!--/usos-->

Relacionado: [std_logic](02-lenguaje-vhdl.md#std-logic)

<a id="algebra-de-boole"></a>
### Álgebra de Boole

**Qué es:** el álgebra de variables que solo valen 0 o 1, con tres operaciones (NOT `a'`, AND `a·b`,
OR `a + b`) y unas leyes para transformar expresiones sin cambiar lo que hacen.

**En el curso:** la tabla de leyes de M01-00 (identidad, complemento, absorción, De Morgan, consenso…) y
la de combinar, la que más se usa al simplificar: `ab'c + abc = ac·(b' + b) = ac`.

**Dónde se rompe:** al escribirlo en VHDL, `and` y `or` no tienen prioridad entre sí: `a and b or c` no
analiza (`only one type of logical operators may be used to combine relation`, M01-02).

**Lo usas en:** <!--usos:algebra-de-boole-->[M01](../M01-introduccion-diseno-digital/README.md) · [00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md)<!--/usos-->

Relacionado: [De Morgan](#de-morgan) · [mapa de Karnaugh](#mapa-de-karnaugh)

<a id="de-morgan"></a>
### Ley de De Morgan

**Qué es:** negar un AND es hacer el OR de las negaciones, y al revés: `(ab)' = a' + b'` y
`(a + b)' = a'·b'`. Por eso con un solo tipo de puerta (solo NAND, o solo NOR) se construye cualquier circuito.

**En el curso:** la demo del bloque 3 de M01 la prueba con un testbench mínimo que recorre los cuatro casos
de `a` y `b`: `not (a and b)` y `(not a) or (not b)` dan lo mismo en las cuatro líneas, y el código de salida es `0`.

**Dónde se rompe:** `not a and b` es `(not a) and b`, no un NAND: en M01-02 el testbench lo dice con
`a=0 b=0: se esperaba y_nand=1 pero el circuito da y_nand=0`.

**Lo usas en:** <!--usos:de-morgan-->[M01](../M01-introduccion-diseno-digital/README.md) · [00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md)<!--/usos-->

Relacionado: [álgebra de Boole](#algebra-de-boole) · [equivalencia](#equivalencia)

<a id="puerta-logica"></a>
### Puerta lógica

**Qué es:** el circuito que hace una operación del álgebra de Boole: AND, OR, NOT, NAND, NOR, XOR y XNOR.
En VHDL cada una es un **operador** (`and`, `or`, `not`…), y una asignación a una señal es su salida.

**En el curso:** `y <= a and b;` en `puerta_and.vhd` (M01-01); las siete en `puertas.vhd` y `puertas2.vhd`
(M01-02). `ghdl --synth` convierte cada operador en una celda: `assign n2_o = a & b;`.

**Dónde se rompe:** una NOT que niega la entrada equivocada solo falla en `a=0 b=1` y `a=1 b=0`; una
salida que nadie asigna vale `U` (`se esperaba y_nand=1 pero el circuito da y_nand=U`).

**Lo usas en:** <!--usos:puerta-logica-->[M01](../M01-introduccion-diseno-digital/README.md) · [00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md) · [02-lab](../M01-introduccion-diseno-digital/02-lab-puertas-y-tablas-de-verdad.md)<!--/usos-->

Relacionado: [tabla de verdad](#tabla-de-verdad) · [Yosys](#yosys)

<a id="tabla-de-verdad"></a>
### Tabla de verdad

**Qué es:** el comportamiento completo de una función combinacional: una fila por cada combinación de las
entradas, con la salida que le toca. Con 2 entradas son 4 filas; con 3, 8; con 4, 16.

**En el curso:** el testbench de cada puerta recorre su tabla entera (`puerta_and: 4 casos OK`); en Surfer
se lee caso a caso moviendo el cursor; en M01-03 la tabla de la función mayoría tiene 8 filas.

**Dónde se rompe:** un testbench que se salta una fila no ve el fallo de esa fila: por eso se prueban todas.

**Lo usas en:** <!--usos:tabla-de-verdad-->[M01](../M01-introduccion-diseno-digital/README.md) · [00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md) · [01-lab](../M01-introduccion-diseno-digital/01-lab-simular-sin-placa.md) · [02-lab](../M01-introduccion-diseno-digital/02-lab-puertas-y-tablas-de-verdad.md) · [03-lab](../M01-introduccion-diseno-digital/03-lab-simplificar-funciones.md) · [01-lab](../M02-introduccion-vhdl/01-lab-entity-y-architecture.md) · [M03](../M03-diseno-combinacional/README.md) · [02-lab](../M03-diseno-combinacional/02-lab-decodificador-7-segmentos.md) · [M06](../M06-simulacion-y-validacion/README.md)<!--/usos-->

Relacionado: [barrido exhaustivo](#barrido-exhaustivo) · [forma canónica](#forma-canonica)

<a id="combinacional-secuencial"></a>
### Circuito combinacional y circuito secuencial

**Qué es:** en un circuito **combinacional** la salida depende solo de las entradas de ahora; en uno
**secuencial**, también de lo que recuerda (su estado), guardado en flip-flops que cambian en el flanco del reloj.

**En el curso:** M01, M02 y M03 son combinacionales (puertas, multiplexor, decodificador, comparador);
M04 y M05, secuenciales (registro, contador, máquina de estados). El ejemplo de M01-00: un contador con
«cuenta» a 1 da 3 y, un flanco después, 4, con las mismas entradas.

**Dónde se rompe:** un proceso que no asigna una salida en todos los caminos deja de ser combinacional sin
querer: aparece un [latch](03-combinacional.md#latch).

**Lo usas en:** <!--usos:combinacional-secuencial-->[M01](../M01-introduccion-diseno-digital/README.md) · [00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md) · [01-lab](../M01-introduccion-diseno-digital/01-lab-simular-sin-placa.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [02-lab](../M03-diseno-combinacional/02-lab-decodificador-7-segmentos.md) · [03-lab](../M03-diseno-combinacional/03-lab-comparador-con-proceso.md) · [M04](../M04-diseno-secuencial/README.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [01-lab](../M04-diseno-secuencial/01-lab-registro.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md)<!--/usos-->

Relacionado: [flip-flop D](04-secuencial.md#flip-flop-d) · [latch](03-combinacional.md#latch)

<a id="forma-canonica"></a>
### Forma canónica (suma de minterms)

**Qué es:** escribir una función con un término AND por cada fila de la tabla que vale 1, todos unidos con
OR. Sale directamente de la tabla, sin pensar, y por eso es larga.

**En el curso:** la mayoría de 3 (`mayoria_canonica`, M01-03) tiene 4 términos de tres variables, uno por
fila a 1. En cada término, `not` va en las variables que valen 0 en esa fila.

**Cómo funciona por dentro:** la canónica de la mayoría da **13 celdas** en Yosys (7 `$and`, 3 `$not`, 3 `$or`)
frente a las **5** de la simplificada `ab + ac + bc`. Sintetizadas para LUTs de 4 entradas, las dos acaban
en **una sola LUT**.

**Dónde se rompe:** un minterm con la negación cambiada hace fallar justo una fila de la canónica.

**Lo usas en:** <!--usos:forma-canonica-->[M01](../M01-introduccion-diseno-digital/README.md) · [00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md) · [03-lab](../M01-introduccion-diseno-digital/03-lab-simplificar-funciones.md)<!--/usos-->

Relacionado: [mapa de Karnaugh](#mapa-de-karnaugh) · [LUT](#lut)

<a id="mapa-de-karnaugh"></a>
### Mapa de Karnaugh

**Qué es:** la tabla de verdad dibujada de forma que las casillas vecinas solo se diferencian en una
variable (orden Gray: 00, 01, 11, 10). Dos unos vecinos son un término con una variable menos.

**En el curso:** el ejemplo de M01-00 y la mayoría de 3 de M01-03 (`ab + ac + bc`); el reto de M01-03
simplifica una función de 4 variables hasta `b'd' + bd`.

**Cómo funciona por dentro:** en M01-00, `f(a, b, c)` vale 1 en las filas 0, 2, 4, 5 y 6. Con `a` en
filas y `bc` en columnas, las columnas 00 y 10 de las dos filas forman un grupo de 4 que «da la vuelta»
por los bordes: dentro solo `c` vale siempre 0 → `c'`. La fila `a = 1`, columnas 00 y 01, es un grupo de 2:
`ab'`. Resultado: `f = c' + ab'`, dos términos en lugar de cinco. Un grupo de 2 quita una variable; de 4,
dos; de 8, tres.

**Dónde se rompe:** columnas en orden binario (00, 01, 10, 11) esconden los grupos; un grupo olvidado hace
fallar una sola fila de la versión simplificada. Lo que garantiza que la simplificación está bien no es el
dibujo, sino el [barrido exhaustivo](#barrido-exhaustivo).

**Lo usas en:** <!--usos:mapa-de-karnaugh-->[M01](../M01-introduccion-diseno-digital/README.md) · [00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md) · [03-lab](../M01-introduccion-diseno-digital/03-lab-simplificar-funciones.md)<!--/usos-->

Relacionado: [forma canónica](#forma-canonica) · [equivalencia](#equivalencia)

<a id="equivalencia"></a>
### Equivalencia de funciones

**Qué es:** dos expresiones son el mismo circuito si dan la misma salida en **todas** las filas de la tabla,
por distintas que parezcan.

**En el curso:** el testbench de M01-03 comprueba en cada fila la canónica contra la tabla, la simplificada
contra la tabla y las dos entre sí. En M01-02, `a xor b` y su versión con AND, OR y NOT dan las mismas filas.

**Dónde se rompe:** comprobar solo unas filas «representativas» deja pasar la expresión que difiere en la única
fila que no se probó.

**Lo usas en:** <!--usos:equivalencia-->[M01](../M01-introduccion-diseno-digital/README.md) · [00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md) · [02-lab](../M01-introduccion-diseno-digital/02-lab-puertas-y-tablas-de-verdad.md) · [03-lab](../M01-introduccion-diseno-digital/03-lab-simplificar-funciones.md)<!--/usos-->

Relacionado: [De Morgan](#de-morgan) · [barrido exhaustivo](#barrido-exhaustivo)

<a id="lut"></a>
### LUT (look-up table)

**Qué es:** el bloque básico de una FPGA: una tablita de verdad programable de 4 a 6 entradas. Cualquier
función combinacional de pocas entradas cabe en **una** LUT, sea cual sea su expresión.

**En el curso:** no hay FPGA, pero Yosys sintetiza «como si»: `synth -lut 4` deja la mayoría canónica y la
simplificada en `$lut 1` cada una (M01-03).

**Dónde se rompe:** contar celdas de Yosys antes de mapear a LUTs exagera la diferencia entre dos
descripciones equivalentes: en la FPGA acaban igual. Simplificar sirve para entender, no para ahorrar.

**Lo usas en:** <!--usos:lut-->[M01](../M01-introduccion-diseno-digital/README.md) · [00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md) · [02-lab](../M01-introduccion-diseno-digital/02-lab-puertas-y-tablas-de-verdad.md) · [03-lab](../M01-introduccion-diseno-digital/03-lab-simplificar-funciones.md)<!--/usos-->

Relacionado: [forma canónica](#forma-canonica) · [flip-flop D](04-secuencial.md#flip-flop-d)

<a id="simular-no-es-emular"></a>
### Simular no es emular

**Qué es:** un simulador **calcula** qué valor tiene cada señal en cada instante según las reglas del
lenguaje; no imita ningún chip concreto. El tiempo es **simulado**: `10 ns` es una marca, no tiempo de tu reloj.

**En el curso:** todo se simula con GHDL, sin placa física. Lo que se comprueba es la lógica; retardos
reales, consumo o si cabe en un chip son otra fase del proyecto.

**Dónde se rompe:** esperar que la simulación diga si el diseño cumple tiempos en una FPGA real: eso es el
[análisis de tiempos](04-secuencial.md#analisis-de-tiempos) de la herramienta del fabricante.

**Lo usas en:** <!--usos:simular-no-es-emular-->[00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md) · [01-lab](../M01-introduccion-diseno-digital/01-lab-simular-sin-placa.md) · [00-his](../M02-introduccion-vhdl/00-historia-y-conceptos.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md)<!--/usos-->

Relacionado: [GHDL](#ghdl) · [simulación por eventos](06-simulacion.md#simulacion-por-eventos)

<a id="flujo-ghdl"></a>
### Analizar, elaborar, simular

**Qué es:** las tres fases con que GHDL lleva un diseño a la simulación. **Analizar** comprueba sintaxis y
tipos de cada fichero y apunta sus unidades en `work`; **elaborar** parte del testbench y conecta todo lo
que hay dentro; **simular** (ejecutar) avanza el tiempo y ejecuta `report` y `assert`.

**En el curso:** los comandos explícitos de cada lab, siempre con `--std=08 --workdir=build`:
`ghdl -a … puerta_and.vhd puerta_and_tb.vhd`, `ghdl -e … puerta_and_tb`, `ghdl -r … puerta_and_tb --assert-level=error`.
`ghdl -i` + `ghdl -m` calcula el orden por ti.

**Dónde se rompe:** analizar el testbench antes que el diseño da `unit "puerta_and" not found in library "work"`;
sin `mkdir -p build`, `directory 'build' set by --workdir= does not exist`.

**Lo usas en:** <!--usos:flujo-ghdl-->[M01](../M01-introduccion-diseno-digital/README.md) · [01-lab](../M01-introduccion-diseno-digital/01-lab-simular-sin-placa.md) · [M02](../M02-introduccion-vhdl/README.md) · [00-his](../M02-introduccion-vhdl/00-historia-y-conceptos.md) · [02-lab](../M02-introduccion-vhdl/02-lab-senales-internas.md)<!--/usos-->

Relacionado: [librería work](#libreria-work) · [unidad obsoleta](#unidad-obsoleta)

<a id="libreria-work"></a>
### Librería `work`

**Qué es:** la librería implícita donde va todo lo que analizas. `entity work.X` no busca un fichero: pide la
entidad `X` que **ya se analizó** y está apuntada en el catálogo.

**En el curso:** el catálogo es `build/work-obj08.cf`, un fichero de texto: tras analizar el M01-01 contiene
`entity puerta_and`, `architecture rtl of puerta_and`, `entity puerta_and_tb` y `architecture sim of puerta_and_tb`.

**Dónde se rompe:** el orden de análisis importa (primero lo que se usa, después lo que lo usa); en M07-01,
`unit "semisumador" not found in library "work"` si se analiza el sumador completo antes.

**Lo usas en:** <!--usos:libreria-work-->[M01](../M01-introduccion-diseno-digital/README.md) · [01-lab](../M01-introduccion-diseno-digital/01-lab-simular-sin-placa.md) · [M02](../M02-introduccion-vhdl/README.md) · [00-his](../M02-introduccion-vhdl/00-historia-y-conceptos.md) · [01-lab](../M02-introduccion-vhdl/01-lab-entity-y-architecture.md) · [03-tip](../M02-introduccion-vhdl/03-tipos-de-datos.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [02-lab](../M03-diseno-combinacional/02-lab-decodificador-7-segmentos.md) · [02-lab](../M04-diseno-secuencial/02-lab-contador.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [01-lab](../M07-buenas-practicas/01-lab-modularidad-y-reutilizacion.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [analizar, elaborar, simular](#flujo-ghdl) · [package](07-buenas-practicas.md#package)

<a id="unidad-obsoleta"></a>
### Unidad obsoleta

**Qué es:** una unidad analizada que depende de otra que se ha vuelto a analizar después. GHDL no se
arriesga a conectarla con una versión que puede haber cambiado de patillas.

**En el curso:** reanalizar solo `puerta_and.vhd` y elaborar da
`architecture "sim" of "puerta_and_tb" is obsoleted by entity "puerta_and"` (M01-01); el mismo mensaje sale
con `mux4`, `cerradura`, `servo` y `sumador_tresbits`.

**Dónde se rompe:** cada vez que se reanaliza a medias. Arreglo: reanalizar también el testbench, o
`ghdl -m`, que detecta lo obsoleto y lo reanaliza.

**Lo usas en:** <!--usos:unidad-obsoleta-->[M01](../M01-introduccion-diseno-digital/README.md) · [01-lab](../M01-introduccion-diseno-digital/01-lab-simular-sin-placa.md) · [M02](../M02-introduccion-vhdl/README.md) · [01-lab](../M02-introduccion-vhdl/01-lab-entity-y-architecture.md) · [01-lab](../M06-simulacion-y-validacion/01-lab-casos-dirigidos-y-exhaustivos.md)<!--/usos-->

Relacionado: [librería work](#libreria-work)

<a id="testbench"></a>
### Testbench

**Qué es:** un fichero VHDL sin puertos que rodea al diseño: le da las entradas, mira las salidas y las
compara con lo esperado. Es la **especificación** del circuito y no se sintetiza.

**En el curso:** cada ejercicio trae `<diseño>_tb.vhd` (`puerta_and_tb.vhd`, `mux4_tb.vhd`, `cerradura_tb.vhd`…)
y termina con una línea como `puerta_and: 4 casos OK`. En «Constrúyelo tú» el testbench viene completo y tú
escribes el diseño.

**Dónde se rompe:** «arreglar» el testbench para que el diseño pase (M06): deja de ser la especificación.
Se cambia solo cuando cambia lo que se pide.

**Lo usas en:** <!--usos:testbench-->[M01](../M01-introduccion-diseno-digital/README.md) · [00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md) · [01-lab](../M01-introduccion-diseno-digital/01-lab-simular-sin-placa.md) · [02-lab](../M01-introduccion-diseno-digital/02-lab-puertas-y-tablas-de-verdad.md) · [03-lab](../M01-introduccion-diseno-digital/03-lab-simplificar-funciones.md) · [M02](../M02-introduccion-vhdl/README.md) · [00-his](../M02-introduccion-vhdl/00-historia-y-conceptos.md) · [01-lab](../M02-introduccion-vhdl/01-lab-entity-y-architecture.md) · [02-lab](../M02-introduccion-vhdl/02-lab-senales-internas.md) · [03-tip](../M02-introduccion-vhdl/03-tipos-de-datos.md) · [M03](../M03-diseno-combinacional/README.md) · [01-lab](../M03-diseno-combinacional/01-lab-multiplexor.md) · [02-lab](../M03-diseno-combinacional/02-lab-decodificador-7-segmentos.md) · [03-lab](../M03-diseno-combinacional/03-lab-comparador-con-proceso.md) · [M04](../M04-diseno-secuencial/README.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [01-lab](../M04-diseno-secuencial/01-lab-registro.md) · [02-lab](../M04-diseno-secuencial/02-lab-contador.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md) · [M05](../M05-maquinas-de-estados/README.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md) · [M06](../M06-simulacion-y-validacion/README.md) · [00-sim](../M06-simulacion-y-validacion/00-simulacion-y-testbench.md) · [01-lab](../M06-simulacion-y-validacion/01-lab-casos-dirigidos-y-exhaustivos.md) · [02-lab](../M06-simulacion-y-validacion/02-lab-medir-tiempos.md) · [03-lab](../M06-simulacion-y-validacion/03-lab-testbench-de-un-diseno-ajeno.md) · [M07](../M07-buenas-practicas/README.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [01-lab](../M07-buenas-practicas/01-lab-modularidad-y-reutilizacion.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [testbench autocomprobado](06-simulacion.md#testbench-autocomprobado) · [DUT](06-simulacion.md#dut)

<a id="barrido-exhaustivo"></a>
### Testbench exhaustivo (barrido)

**Qué es:** un testbench que recorre **todas** las combinaciones de las entradas con un bucle, y compara
cada salida con lo esperado. Solo es posible cuando caben: `n` bits de entrada son `2^n` casos.

**En el curso:** M01-03 recorre las 8 filas de la mayoría; M06-01 hace 128 casos del sumador de 3 bits
(7 bits de entrada) contra un [modelo de referencia](06-simulacion.md#modelo-de-referencia) con enteros, y
M06-03, los 256 bytes del detector de paridad.

**Cómo funciona por dentro:** a 10 ns por caso, 128 casos son 1,28 µs simulados (la fase 2 del M06-01 acaba
en `@1430ns`); 256 casos, 2,56 µs. Un sumador de 8 bits con `cin` (17 bits) ya son 131 072 casos; uno de 16
bits, unos 8600 millones: ahí no cabe y se usan aleatorios y esquinas.

**Dónde se rompe:** en M06-01 el error `b(2) and c2` pasa los 15 casos dirigidos y lo caza el barrido:
`1 + 7 + 0: se esperaba 8, pero el circuito da 0`.

**Lo usas en:** <!--usos:barrido-exhaustivo-->[M01](../M01-introduccion-diseno-digital/README.md) · [00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md) · [03-lab](../M01-introduccion-diseno-digital/03-lab-simplificar-funciones.md) · [M06](../M06-simulacion-y-validacion/README.md) · [01-lab](../M06-simulacion-y-validacion/01-lab-casos-dirigidos-y-exhaustivos.md) · [03-lab](../M06-simulacion-y-validacion/03-lab-testbench-de-un-diseno-ajeno.md)<!--/usos-->

Relacionado: [casos dirigidos](06-simulacion.md#caso-dirigido) · [comparación de casos de prueba](06-simulacion.md#comparacion-casos)

<a id="ghdl"></a>
### GHDL

**Qué es:** compilador y simulador libre de VHDL, de línea de comandos. También sintetiza (`ghdl --synth`)
a una netlist en Verilog.

**En el curso:** GHDL 4.1.0, siempre con `--std=08` (VHDL-2008) y `--workdir=build`. Las fichas de
[`comandos-lab.md`](../comandos-lab.md) explican cada orden; la placa virtual lo usa por dentro.

**Dónde se rompe:** sin `--assert-level=error`, un fallo de `assert` sale en pantalla pero el
[código de salida](06-simulacion.md#assert-level) es 0.

**Lo usas en:** <!--usos:ghdl-->[M01](../M01-introduccion-diseno-digital/README.md) · [00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md) · [01-lab](../M01-introduccion-diseno-digital/01-lab-simular-sin-placa.md) · [02-lab](../M01-introduccion-diseno-digital/02-lab-puertas-y-tablas-de-verdad.md) · [M02](../M02-introduccion-vhdl/README.md) · [00-his](../M02-introduccion-vhdl/00-historia-y-conceptos.md) · [01-lab](../M02-introduccion-vhdl/01-lab-entity-y-architecture.md) · [02-lab](../M02-introduccion-vhdl/02-lab-senales-internas.md) · [03-tip](../M02-introduccion-vhdl/03-tipos-de-datos.md) · [M03](../M03-diseno-combinacional/README.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [01-lab](../M03-diseno-combinacional/01-lab-multiplexor.md) · [03-lab](../M03-diseno-combinacional/03-lab-comparador-con-proceso.md) · [02-lab](../M04-diseno-secuencial/02-lab-contador.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md) · [M06](../M06-simulacion-y-validacion/README.md) · [00-sim](../M06-simulacion-y-validacion/00-simulacion-y-testbench.md) · [M07](../M07-buenas-practicas/README.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [01-lab](../M07-buenas-practicas/01-lab-modularidad-y-reutilizacion.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [comparación de simuladores](#comparacion-simuladores) · [analizar, elaborar, simular](#flujo-ghdl)

<a id="surfer"></a>
### Surfer

**Qué es:** el visor de ondas del curso, como extensión de VS Code. Enseña la **grabación** de una
simulación; no es algo vivo.

**En el curso:** `ghdl -r … --wave=build/wave.ghw` graba; un clic en `wave.ghw` lo abre. Se añaden señales
desde **Scopes**, se cambia el formato de un bus a **Unsigned** o **Signed** y se mide con el cursor
([guía de Surfer](../surfer.md)).

**Dónde se rompe:** si cambias el VHDL y no vuelves a simular, Surfer sigue enseñando la grabación anterior.
Las variables de un proceso y los mensajes de `report` no se ven en Surfer.

**Lo usas en:** <!--usos:surfer-->[M01](../M01-introduccion-diseno-digital/README.md) · [01-lab](../M01-introduccion-diseno-digital/01-lab-simular-sin-placa.md) · [03-lab](../M01-introduccion-diseno-digital/03-lab-simplificar-funciones.md) · [M02](../M02-introduccion-vhdl/README.md) · [00-his](../M02-introduccion-vhdl/00-historia-y-conceptos.md) · [01-lab](../M02-introduccion-vhdl/01-lab-entity-y-architecture.md) · [02-lab](../M02-introduccion-vhdl/02-lab-senales-internas.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [01-lab](../M03-diseno-combinacional/01-lab-multiplexor.md) · [M04](../M04-diseno-secuencial/README.md) · [01-lab](../M04-diseno-secuencial/01-lab-registro.md) · [02-lab](../M04-diseno-secuencial/02-lab-contador.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md) · [M05](../M05-maquinas-de-estados/README.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md) · [M06](../M06-simulacion-y-validacion/README.md) · [00-sim](../M06-simulacion-y-validacion/00-simulacion-y-testbench.md) · [01-lab](../M06-simulacion-y-validacion/01-lab-casos-dirigidos-y-exhaustivos.md) · [02-lab](../M06-simulacion-y-validacion/02-lab-medir-tiempos.md) · [01-lab](../M07-buenas-practicas/01-lab-modularidad-y-reutilizacion.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [comparación de visores](#comparacion-visores) · [placa virtual](#placa-virtual)

<a id="yosys"></a>
### Yosys

**Qué es:** herramienta libre de síntesis: lee la netlist que deja `ghdl --synth`, la optimiza, cuenta sus
celdas (`stat`) y dibuja el esquema (`show`).

**En el curso:** `puertas` da 3 celdas (M01-02); la mayoría, 13 frente a 5 (M01-03); `mux4` 6 celdas con
tres `$mux` frente a 7 con un `$pmux` en `mux4_sel` (M03-01); el contador, `$add_4` y `$sdffe_4` (M04-02).

**Dónde se rompe:** `build/puertas.svg` no aparece si Yosys se lanza antes de `ghdl --synth` o fuera de la
carpeta del ejercicio.

**Lo usas en:** <!--usos:yosys-->[M01](../M01-introduccion-diseno-digital/README.md) · [00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md) · [01-lab](../M01-introduccion-diseno-digital/01-lab-simular-sin-placa.md) · [02-lab](../M01-introduccion-diseno-digital/02-lab-puertas-y-tablas-de-verdad.md) · [03-lab](../M01-introduccion-diseno-digital/03-lab-simplificar-funciones.md) · [00-his](../M02-introduccion-vhdl/00-historia-y-conceptos.md) · [01-lab](../M02-introduccion-vhdl/01-lab-entity-y-architecture.md) · [02-lab](../M02-introduccion-vhdl/02-lab-senales-internas.md) · [M03](../M03-diseno-combinacional/README.md) · [00-des](../M03-diseno-combinacional/00-describir-combinacional.md) · [01-lab](../M03-diseno-combinacional/01-lab-multiplexor.md) · [03-lab](../M03-diseno-combinacional/03-lab-comparador-con-proceso.md) · [01-lab](../M04-diseno-secuencial/01-lab-registro.md) · [02-lab](../M04-diseno-secuencial/02-lab-contador.md) · [01-lab](../M07-buenas-practicas/01-lab-modularidad-y-reutilizacion.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [síntesis](02-lenguaje-vhdl.md#sintesis) · [LUT](#lut)

<a id="placa-virtual"></a>
### Placa virtual

**Qué es:** una simulación **en vivo** de tu diseño, con interruptores, LEDs, display, teclado y
osciloscopio en el navegador. La mueve cocotb sobre GHDL ([página de la placa](../placa-virtual.md)).

**En el curso:** `scripts/placa.sh <carpeta>` lee el `placa.yaml` del ejercicio y abre el puerto 8080; enseña
también el esquema sintetizado por Yosys.

**Dónde se rompe:** `port is already allocated` si hay otra placa abierta. Y que «en la placa parezca bien»
no garantiza nada: un bit mal en el 9 del display se ve «casi bien» (M03-02).

**Lo usas en:** <!--usos:placa-virtual-->[M01](../M01-introduccion-diseno-digital/README.md) · [01-lab](../M01-introduccion-diseno-digital/01-lab-simular-sin-placa.md) · [02-lab](../M01-introduccion-diseno-digital/02-lab-puertas-y-tablas-de-verdad.md) · [01-lab](../M02-introduccion-vhdl/01-lab-entity-y-architecture.md) · [M03](../M03-diseno-combinacional/README.md) · [01-lab](../M03-diseno-combinacional/01-lab-multiplexor.md) · [02-lab](../M03-diseno-combinacional/02-lab-decodificador-7-segmentos.md) · [03-lab](../M03-diseno-combinacional/03-lab-comparador-con-proceso.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [01-lab](../M04-diseno-secuencial/01-lab-registro.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md) · [M05](../M05-maquinas-de-estados/README.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md) · [00-sim](../M06-simulacion-y-validacion/00-simulacion-y-testbench.md) · [01-lab](../M07-buenas-practicas/01-lab-modularidad-y-reutilizacion.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [testbench](#testbench) · [¿la placa o el testbench?](README.md#preguntas-frecuentes)
