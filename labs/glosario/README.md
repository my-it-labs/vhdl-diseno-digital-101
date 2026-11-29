# Glosario

[← Volver al inicio](../../README.md)

Conceptos del curso, una ficha por término: qué es, cómo aparece en los ejercicios (con sus ficheros,
señales y mensajes reales), dónde se rompe y en qué páginas lo usas. Cada página del curso enlaza aquí la
primera vez que nombra un término.

## Hojas

- [Glosario 1 — Diseño digital y herramientas del curso](01-diseno-digital.md) (M01)
- [Glosario 2 — El lenguaje VHDL](02-lenguaje-vhdl.md) (M02)
- [Glosario 3 — Diseño combinacional](03-combinacional.md) (M03)
- [Glosario 4 — Diseño secuencial](04-secuencial.md) (M04)
- [Glosario 5 — Máquinas de estados](05-maquinas-de-estados.md) (M05)
- [Glosario 6 — Simulación y validación](06-simulacion.md) (M06)
- [Glosario 7 — Buenas prácticas](07-buenas-practicas.md) (M07)

<a id="preguntas-frecuentes"></a>
## Preguntas frecuentes

**¿Señal o variable?** Una señal es un cable: se declara en la arquitectura, se ve fuera del proceso y en
Surfer, y dentro de un proceso cambia al terminar (gana la última asignación). Una variable vive dentro del
proceso y cambia en el momento. Si dudas, señal: es lo que verás en las ondas. Ver
[señal interna](02-lenguaje-vhdl.md#senal-interna) y [variable](03-combinacional.md#variable).

**¿`when … else` o `with … select`?** `when … else` mira las condiciones en orden y la primera gana: úsalo
cuando hay prioridad (codificador de prioridad). `with … select` es una tabla con todas las opciones al mismo
nivel: multiplexor, decodificador, ALU. En el `mux4`, la primera da tres `$mux` en cadena y la segunda un
`$pmux`. Ver [la comparación](03-combinacional.md#comparacion-asignaciones).

**¿`process(all)` o una lista de sensibilidad a mano?** En lógica combinacional, siempre `process(all)`: con
`process(a)` el comparador falla en simulación cuando solo cambia `b`, y la síntesis fabrica otra cosa sin
avisar. En un proceso con reloj, `process (clk)` y todo dentro de `if rising_edge(clk)`. Ver
[lista de sensibilidad](03-combinacional.md#lista-de-sensibilidad).

**¿Por qué me sale un latch?** Porque en algún camino de un proceso combinacional una salida no recibe valor
y tiene que recordar el anterior. Arreglo: un valor por defecto al principio del proceso, o asignar en todas
las ramas (`else`, `others`). No con `--latches`. Ver [latch](03-combinacional.md#latch) y
[valor por defecto](03-combinacional.md#valor-por-defecto).

**¿Reset síncrono o asíncrono?** En el curso, síncrono: se mira dentro del `rising_edge(clk)` y actúa en el
flanco, como todo lo demás. El asíncrono actúa sin esperar al reloj; es una decisión de la especificación, no
un detalle: el testbench del registro lo rechaza porque exige que nada cambie entre flancos. Ver
[la comparación](04-secuencial.md#comparacion-reset).

**¿Por qué no `rising_edge(tick)`?** Porque `tick` lo genera la lógica y usarlo como reloj crea un segundo
reloj que llega más tarde, por otro camino del chip. En M04-03 el reset deja de actuar (1980 ns en lugar de
1000 tras un reset) y en hardware da fallos de tiempos que la simulación no enseña. Se usa como enable:
`if rising_edge(clk) then if tick = '1' then …`. Ver [reloj derivado](04-secuencial.md#reloj-derivado).

**¿Moore o Mealy?** Empieza por Moore: la salida solo mira el estado, cambia en el flanco y sale limpia del
registro. Mealy responde en el mismo ciclo y con menos estados, pero un pico en una entrada llega a la salida.
Todas las máquinas del curso son de Moore. Ver [la comparación](05-maquinas-de-estados.md#comparacion-moore-mealy).

**¿Por qué la cerradura avanza dos veces con una tecla?** Porque la FSM mira sus entradas en cada flanco y la
tecla le llega más de un ciclo. Cada evento tiene que ser un [pulso de un ciclo](05-maquinas-de-estados.md#pulso-de-un-ciclo);
si viene de un botón, lo fabrica un [detector de pulsación](05-maquinas-de-estados.md#detector-de-pulsacion).

**¿`unsigned`, `integer` o `std_logic_vector` para contar?** `unsigned(3 downto 0)` desborda solo y tiene el
ancho justo; `natural range 0 to 15` también, pero hay que escribir la vuelta a 0; un `integer` sin `range` son
32 flip-flops. `std_logic_vector` no es un número: no se suma. Ver [entero con rango](02-lenguaje-vhdl.md#entero-con-rango)
y [desbordamiento](04-secuencial.md#desbordamiento).

**¿La placa o el testbench?** Los dos, para cosas distintas. El testbench con `--assert-level=error`
**garantiza** que el diseño cumple en todos los casos, cada vez; Surfer sirve para **entender** qué pasa y en
qué instante; la placa virtual, para **jugar** con el diseño. Que en la placa «parezca bien» no prueba nada: un
bit mal en el 9 del display se ve casi igual. Ver [la comparación](06-simulacion.md#comparacion-garantizar).

**¿Por qué el testbench dice «OK» si hay errores?** Porque se simuló sin `--assert-level=error`: GHDL avisa de
cada fallo, sigue, ejecuta el `report` final y sale con código 0. Con la opción, para en el primer fallo y
sale con 1. Ver [`--assert-level=error`](06-simulacion.md#assert-level).

**¿Casos dirigidos o exhaustivos?** Los dos. Los dirigidos documentan la intención con un mensaje claro; el
barrido exhaustivo contra un modelo de referencia caza lo que no se te ocurrió (`1 + 7 + 0` en el sumador),
siempre que quepan las combinaciones. Ver [la comparación](06-simulacion.md#comparacion-casos).

**¿El testbench falla: cambio el diseño o el testbench?** El diseño. El testbench es la especificación; solo
se cambia cuando cambia lo que se pide. Ver [testbench](01-diseno-digital.md#testbench).

**¿GHDL, ModelSim, Vivado o nvc? ¿Surfer o GTKWave?** En el curso, GHDL y Surfer: libres y dentro del
Codespace. Los demás simuladores hacen lo mismo con otras licencias y entornos. Ver
[simuladores](01-diseno-digital.md#comparacion-simuladores) y [visores](01-diseno-digital.md#comparacion-visores).

**¿`entity work.X` o `component`?** En código nuevo, `entity work.X`: más corto y comprobado al analizar.
`component` aparece en código antiguo y con piezas de terceros. Ver
[la comparación](07-buenas-practicas.md#comparacion-instanciar).

## Índice alfabético

**A**

- [Álgebra de Boole](01-diseno-digital.md#algebra-de-boole)
- [ALU (unidad aritmético-lógica)](03-combinacional.md#alu)
- [Análisis de tiempos (timing)](04-secuencial.md#analisis-de-tiempos)
- [Analizar, elaborar, simular](01-diseno-digital.md#flujo-ghdl)
- [Ancho del resultado y `resize`](03-combinacional.md#ancho-y-resize)
- [Aplanado (flatten)](07-buenas-practicas.md#aplanado)
- [Architecture](02-lenguaje-vhdl.md#architecture)
- [Asignación concurrente (concurrencia)](02-lenguaje-vhdl.md#asignacion-concurrente)
- [Asignación condicional (`when … else`)](03-combinacional.md#asignacion-condicional)
- [Asignación selectiva (`with … select`)](03-combinacional.md#asignacion-selectiva)
- [`assert`, `report` y `severity`](06-simulacion.md#assert)
- [`--assert-level=error` y el código de salida](06-simulacion.md#assert-level)

**B**

- [Bit y bus](01-diseno-digital.md#bit-y-bus)

**C**

- [Cabecera del fichero](07-buenas-practicas.md#cabecera)
- [Caja negra](06-simulacion.md#caja-negra)
- [Caso dirigido](06-simulacion.md#caso-dirigido)
- [Ciclo delta](06-simulacion.md#ciclo-delta)
- [Circuito combinacional y circuito secuencial](01-diseno-digital.md#combinacional-secuencial)
- [Cobertura](06-simulacion.md#cobertura)
- [Codificación de estados](05-maquinas-de-estados.md#codificacion-de-estados)
- [Codificador de prioridad](03-combinacional.md#codificador-de-prioridad)
- [Comparación: dos procesos o uno](05-maquinas-de-estados.md#comparacion-procesos)
- [Comparación: `entity work.X` o `component`](07-buenas-practicas.md#comparacion-instanciar)
- [Comparación: Moore o Mealy](05-maquinas-de-estados.md#comparacion-moore-mealy)
- [Comparación: qué casos de prueba](06-simulacion.md#comparacion-casos)
- [Comparación: qué forma de asignación](03-combinacional.md#comparacion-asignaciones)
- [Comparación: qué simulador](01-diseno-digital.md#comparacion-simuladores)
- [Comparación: qué visor de ondas](01-diseno-digital.md#comparacion-visores)
- [Comparación: reset síncrono o asíncrono](04-secuencial.md#comparacion-reset)
- [Comparación: testbench, Surfer o placa](06-simulacion.md#comparacion-garantizar)
- [Comparación: tick como enable o como reloj](04-secuencial.md#comparacion-temporizacion)
- [Comparación: VHDL o Verilog](02-lenguaje-vhdl.md#comparacion-hdl)
- [Comparador](03-combinacional.md#comparador)
- [Contador](04-secuencial.md#contador)
- [Convenio de nombres](07-buenas-practicas.md#convenio-de-nombres)

**D**

- [Decodificador](03-combinacional.md#decodificador)
- [Desbordamiento](04-secuencial.md#desbordamiento)
- [Detector de pulsación](05-maquinas-de-estados.md#detector-de-pulsacion)
- [Diagrama de estados](05-maquinas-de-estados.md#diagrama-de-estados)
- [Diseño síncrono](04-secuencial.md#diseno-sincrono)
- [Display de 7 segmentos](03-combinacional.md#display-7-segmentos)
- [Driver y doble driver](02-lenguaje-vhdl.md#doble-driver)
- [DUT (Device Under Test)](06-simulacion.md#dut)

**E**

- [Enable (habilitación)](04-secuencial.md#enable)
- [Entero con rango (`integer range`, `natural`)](02-lenguaje-vhdl.md#entero-con-rango)
- [Entity](02-lenguaje-vhdl.md#entity)
- [Equivalencia de funciones](01-diseno-digital.md#equivalencia)
- [Esquinas y casos límite](06-simulacion.md#caso-limite)
- [Etiqueta de proceso o instancia](07-buenas-practicas.md#etiqueta)

**F**

- [Flanco de subida (`rising_edge`)](04-secuencial.md#flanco-de-subida)
- [Flip-flop D](04-secuencial.md#flip-flop-d)
- [Forma canónica (suma de minterms)](01-diseno-digital.md#forma-canonica)

**G**

- [Generic](04-secuencial.md#generic)
- [GHDL](01-diseno-digital.md#ghdl)

**I**

- [Instancia](07-buenas-practicas.md#instancia)

**J**

- [Jerarquía de entidades](07-buenas-practicas.md#jerarquia)

**L**

- [Latch](03-combinacional.md#latch)
- [Lenguaje de descripción hardware (VHDL)](02-lenguaje-vhdl.md#hdl)
- [Ley de De Morgan](01-diseno-digital.md#de-morgan)
- [Librería `work`](01-diseno-digital.md#libreria-work)
- [Lista de sensibilidad](03-combinacional.md#lista-de-sensibilidad)
- [Lógica de siguiente estado (`estado_sig`)](05-maquinas-de-estados.md#estado-siguiente)
- [LUT (look-up table)](01-diseno-digital.md#lut)

**M**

- [Mapa de Karnaugh](01-diseno-digital.md#mapa-de-karnaugh)
- [Máquina de estados (FSM)](05-maquinas-de-estados.md#maquina-de-estados)
- [Máquina de Mealy](05-maquinas-de-estados.md#mealy)
- [Máquina de Moore](05-maquinas-de-estados.md#moore)
- [Medir tiempos con `now`](06-simulacion.md#medir-con-now)
- [Modelo de dos procesos](05-maquinas-de-estados.md#modelo-de-dos-procesos)
- [Modelo de referencia](06-simulacion.md#modelo-de-referencia)
- [Multiplexor](03-combinacional.md#multiplexor)

**N**

- [Número mágico](07-buenas-practicas.md#numero-magico)

**P**

- [Package](07-buenas-practicas.md#package)
- [Patrón de fallo](06-simulacion.md#patron-de-fallo)
- [Placa virtual](01-diseno-digital.md#placa-virtual)
- [Prescaler (divisor)](04-secuencial.md#prescaler)
- [Proceso combinacional (`process(all)`)](03-combinacional.md#proceso-combinacional)
- [Puerta lógica](01-diseno-digital.md#puerta-logica)
- [Pulso de un ciclo](05-maquinas-de-estados.md#pulso-de-un-ciclo)
- [PWM (modulación por ancho de pulso)](04-secuencial.md#pwm)

**R**

- [Registro](04-secuencial.md#registro)
- [Registro de desplazamiento](04-secuencial.md#registro-de-desplazamiento)
- [Registro de estado](05-maquinas-de-estados.md#registro-de-estado)
- [Regresión](07-buenas-practicas.md#regresion)
- [Reloj](04-secuencial.md#reloj)
- [Reloj derivado](04-secuencial.md#reloj-derivado)
- [Reset síncrono (y asíncrono)](04-secuencial.md#reset-sincrono)
- [Revisión de código con lista de comprobación](07-buenas-practicas.md#revision-de-codigo)
- [ROM constante](03-combinacional.md#rom-constante)

**S**

- [Señal interna](02-lenguaje-vhdl.md#senal-interna)
- [Simulación por eventos](06-simulacion.md#simulacion-por-eventos)
- [Simular no es emular](01-diseno-digital.md#simular-no-es-emular)
- [Síntesis](02-lenguaje-vhdl.md#sintesis)
- [Sistema digital](01-diseno-digital.md#sistema-digital)
- [`std_logic` (los 9 valores)](02-lenguaje-vhdl.md#std-logic)
- [Surfer](01-diseno-digital.md#surfer)

**T**

- [Tabla de transiciones](05-maquinas-de-estados.md#tabla-de-transiciones)
- [Tabla de verdad](01-diseno-digital.md#tabla-de-verdad)
- [Testbench](01-diseno-digital.md#testbench)
- [Testbench autocomprobado](06-simulacion.md#testbench-autocomprobado)
- [Testbench exhaustivo (barrido)](01-diseno-digital.md#barrido-exhaustivo)
- [Tick](04-secuencial.md#tick)
- [Tipado fuerte y conversiones](02-lenguaje-vhdl.md#tipado-fuerte)
- [Tipo enumerado](05-maquinas-de-estados.md#tipo-enumerado)
- [Tipo resuelto](02-lenguaje-vhdl.md#tipo-resuelto)
- [Transición](05-maquinas-de-estados.md#transicion)

**U**

- [Unidad obsoleta](01-diseno-digital.md#unidad-obsoleta)
- [`unsigned` y `signed`](02-lenguaje-vhdl.md#unsigned-signed)

**V**

- [Valor por defecto](03-combinacional.md#valor-por-defecto)
- [Variable](03-combinacional.md#variable)
- [VHDL-2008](02-lenguaje-vhdl.md#vhdl-2008)

**Y**

- [Yosys](01-diseno-digital.md#yosys)
