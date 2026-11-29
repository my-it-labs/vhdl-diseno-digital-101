# Glosario 6 — Simulación y validación

[← Hoja anterior](05-maquinas-de-estados.md) · [Índice del glosario](README.md) · [Siguiente hoja →](07-buenas-practicas.md)

Cómo se demuestra en simulación que un diseño cumple: cómo avanza el tiempo (eventos y ciclos delta), el
testbench autocomprobado y su DUT, `assert`/`report`/`severity`, `--assert-level=error` y el código de
salida, los tipos de caso de prueba, el modelo de referencia, la cobertura, medir tiempos con `now` y leer el
patrón de los fallos. Se presentan en M06, aunque `assert` y `--assert-level=error` se usan desde M01.

---

<a id="mapa"></a>
## 1. El mapa de familias

✔ = lo usas en el curso · ○ = hermano que no usamos · ✘ = anti-patrón que se ve en un lab.

```text
Tipos de caso de prueba
├── ✔ Dirigidos (elegidos a mano, cada uno con una razón) · M06-01, M06-03
├── ✔ Exhaustivos contra un modelo de referencia .......... M01-03, M06-01, M06-03
├── ✔ Esquinas y límites ................................... M06-03
└── ○ Aleatorios (cuando no caben todas las combinaciones)

Garantizar, entender, jugar
├── ✔ ghdl -r + assert + --assert-level=error: garantizar · todo el curso
├── ✔ Surfer: entender qué pasa y en qué instante ........ todo el curso
└── ✔ Placa virtual: jugar con el diseño en vivo ......... todo el curso

Marcos de verificación
├── ✔ VHDL puro con assert y procedimientos (probar, comprobar) · M01 a M07
├── ○ OSVVM (aleatorios con restricciones, cobertura funcional, informes)
├── ○ UVVM (comprobaciones, registro de fallos, modelos de buses)
└── ○ cocotb (testbenches en Python; la placa virtual lo usa por dentro)

Simular con un fallo
├── ✔ Con --assert-level=error: para en el primero y sale con 1 · garantizar
├── ✔ Sin la opción, sabiendo que el código no sirve: ver todos los fallos · diagnosticar
└── ✘ «Arreglar» el testbench para que pase ................. M06-01, M06-03
```

<a id="comparacion-casos"></a>
### Comparación: qué casos de prueba

| | ✔ Dirigidos | ✔ Exhaustivos con modelo | ✔ Esquinas | ○ Aleatorios |
|--|--|--|--|--|
| **Cómo funciona** | Casos escritos a mano con su resultado al lado | Un bucle recorre todo; un modelo calcula lo esperado de otra forma | 0, el máximo, todos a 1, un solo 1, fuera de rango | Entradas al azar contra el modelo |
| **Cuándo se elige** | Siempre: documentan la intención | Cuando caben: `2^n` casos | Siempre: es donde se esconden los errores | Cuando no caben (un sumador de 32 bits) |
| **Qué cuesta** | Solo prueban lo que se te ocurrió | Escribir un modelo distinto del diseño | Pensar los límites | Reproducir un fallo; medir qué se ha cubierto |
| **En el curso** | 15 del sumador: no ven `1 + 7 + 0` | 128 del sumador lo cazan; 256 del comparador y de la paridad | `10000000` y `11111111` en la paridad | — |

<a id="comparacion-garantizar"></a>
### Comparación: testbench, Surfer o placa

| | ✔ `ghdl -r` + `assert` | ✔ Surfer | ✔ Placa virtual |
|--|--|--|--|
| **Qué es** | La simulación que se comprueba sola | La grabación de la simulación | Una simulación en vivo, con interruptores y LEDs |
| **Para qué** | **Garantizar** que cumple, en todos los casos, cada vez | **Entender** qué pasa y en qué instante | **Jugar** con el diseño |
| **En el curso** | `sumador_tresbits: 143 casos OK` y código 0 | Medir con el cursor el pulso del servo | Abrir la cerradura con el teclado |

---

## 2. Los conceptos

<a id="testbench-autocomprobado"></a>
### Testbench autocomprobado

**Qué es:** un testbench que no necesita que nadie mire las ondas: aplica cada caso, compara la salida con lo
esperado y avisa con un mensaje que dice qué entrada, qué se esperaba y qué ha salido.

**En el curso:** el procedimiento `probar(…)` del `sumador_completo_tb` (M06-00): pone las entradas,
`wait for T`, `assert … report "…: se esperaba …, pero el circuito da …" severity error`. Termina con
`report "sumador_completo: 8 casos OK"` y `std.env.finish`.

**Dónde se rompe:** un mensaje «falla el caso 3» obliga a abrir las ondas; uno con esperado y obtenido suele
bastar (así se encontró el error del servo).

**Lo usas en:** <!--usos:testbench-autocomprobado-->[M06](../M06-simulacion-y-validacion/README.md) · [00-sim](../M06-simulacion-y-validacion/00-simulacion-y-testbench.md)<!--/usos-->

Relacionado: [testbench](01-diseno-digital.md#testbench) · [assert](#assert)

<a id="dut"></a>
### DUT (Device Under Test)

**Qué es:** el diseño que se prueba, colocado dentro del testbench.

**En el curso:** la instancia `dut: entity work.sumador_completo port map (…)`; en Surfer, sus señales internas
están en **Scopes** → `<nombre>_tb` → `dut` (`suma` de la ALU, `estado` de la cerradura, `div` del intermitente).

**Dónde se rompe:** buscar una señal interna en el testbench en vez de en `dut`.

**Lo usas en:** <!--usos:dut-->[00-sim](../M06-simulacion-y-validacion/00-simulacion-y-testbench.md)<!--/usos-->

Relacionado: [instancia](07-buenas-practicas.md#instancia)

<a id="simulacion-por-eventos"></a>
### Simulación por eventos

**Qué es:** un **evento** es un cambio de valor en una señal. El simulador no avanza de nanosegundo en
nanosegundo: salta al siguiente instante en que hay algo que hacer. El tiempo solo avanza con `wait`.

**En el curso:** la demo del bloque 1 de M01 con `--disp-time`: `Now is 0ms`, `10ns`, `20ns`, y ningún
`Now is 5ns`; pedir `--stop-time=25ns` acaba en `@20ns`, el último instante con algo que hacer.

**Cómo funciona por dentro:** lo que cuesta es el número de eventos, no el tiempo simulado: los 143 casos de
10 ns del sumador (1440 ns) simulan en una fracción de segundo, y los 3,6 ms del servo tardan alrededor de un
segundo real.

**Dónde se rompe:** asignar `a <= '1'` y mirar la salida sin esperar: todavía tiene el valor de antes.

**Lo usas en:** <!--usos:simulacion-por-eventos-->[M06](../M06-simulacion-y-validacion/README.md) · [00-sim](../M06-simulacion-y-validacion/00-simulacion-y-testbench.md) · [02-lab](../M06-simulacion-y-validacion/02-lab-medir-tiempos.md)<!--/usos-->

Relacionado: [ciclo delta](#ciclo-delta) · [simular no es emular](01-diseno-digital.md#simular-no-es-emular)

<a id="ciclo-delta"></a>
### Ciclo delta

**Qué es:** cada uno de los pasos sucesivos en que se recalculan las señales **dentro del mismo instante**
simulado: cambia una, se recalculan las que dependen de ella, y así hasta que todo se calma.

**En el curso:** `Now is 10ns +0`, `+1`, `+2` en M01: en `+0` el testbench despierta, en `+1` cambian `a` y
`b`, en `+2` las salidas de las puertas.

**Cómo funciona por dentro:** en M06-00, el sumador de 3 bits con `2 + 1 + 1` deja tres registros con el mismo
`t: 3920.0` en la placa virtual: `s` vale 2, luego 0 y luego 4, mientras el acarreo de la columna 0 llega a la
1 y el de la 1 a la 2. Vale el último: 4.

**Dónde se rompe:** comprobar antes de que acaben los deltas; por eso `probar` espera `wait for T` antes del `assert`.

**Lo usas en:** <!--usos:ciclo-delta-->[M01](../M01-introduccion-diseno-digital/README.md) · [00-sim](../M06-simulacion-y-validacion/00-simulacion-y-testbench.md)<!--/usos-->

Relacionado: [simulación por eventos](#simulacion-por-eventos)

<a id="assert"></a>
### `assert`, `report` y `severity`

**Qué es:** `assert condición report "mensaje" severity nivel;` comprueba algo que **debe** ser verdad y, si no,
escribe el mensaje. `report` solo es el `echo` de VHDL (`severity note`). Los niveles: `note`, `warning`,
`error` (lo que usan los testbenches del curso) y `failure` (GHDL para siempre).

**En el curso:** todos los testbenches; la salida es `fichero:línea:columna:@instante:(assertion error): …`,
por ejemplo `sumador_completo_tb.vhd:25:7:@40ns:(assertion error): a=0 b=1 cin=1: se esperaba 10, pero el
circuito da 00`. El vigilante del servo usa `failure`.

**Dónde se rompe:** un `assert … severity error` no para la simulación por sí solo: hace falta
[`--assert-level=error`](#assert-level). Ni `report` ni `assert` se ven en Surfer: salen en la terminal.

**Lo usas en:** <!--usos:assert-->[M06](../M06-simulacion-y-validacion/README.md)<!--/usos-->

Relacionado: [testbench autocomprobado](#testbench-autocomprobado)

<a id="assert-level"></a>
### `--assert-level=error` y el código de salida

**Qué es:** la opción de `ghdl -r` que hace que un `assert` de nivel `error` o más **pare** la simulación y que
GHDL termine con código de salida 1. Sin ella, avisa, sigue y termina con 0.

**En el curso:** todos los comandos del curso la llevan, y `echo $?` enseña el código. En M06-00, el sumador
con `c1 and c2` sin la opción da cuatro fallos, `8 casos OK` y **0**; con ella, `ghdl:error: assertion failed`
y **1**.

**Dónde se rompe:** un `make test` o una integración continua que mire el código de salida daría por bueno un
diseño roto (CI engañoso). Simular sin la opción sirve para **diagnosticar** (ver todos los fallos y su
patrón); para **garantizar**, siempre con ella.

**Lo usas en:** <!--usos:assert-level-->[M01](../M01-introduccion-diseno-digital/README.md) · [01-lab](../M01-introduccion-diseno-digital/01-lab-simular-sin-placa.md) · [03-lab](../M01-introduccion-diseno-digital/03-lab-simplificar-funciones.md) · [01-lab](../M02-introduccion-vhdl/01-lab-entity-y-architecture.md) · [03-tip](../M02-introduccion-vhdl/03-tipos-de-datos.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md) · [M06](../M06-simulacion-y-validacion/README.md) · [00-sim](../M06-simulacion-y-validacion/00-simulacion-y-testbench.md) · [01-lab](../M06-simulacion-y-validacion/01-lab-casos-dirigidos-y-exhaustivos.md) · [02-lab](../M06-simulacion-y-validacion/02-lab-medir-tiempos.md)<!--/usos-->

Relacionado: [patrón de fallo](#patron-de-fallo) · [regresión](07-buenas-practicas.md#regresion)

<a id="caso-dirigido"></a>
### Caso dirigido

**Qué es:** un caso de prueba elegido a mano, con una razón y su resultado escrito al lado. Documenta la
intención y da el mensaje más claro.

**En el curso:** la fase 1 del `sumador_tresbits_tb` (M06-01): 15 casos, `fase 1: 15 casos dirigidos OK` a los
150 ns; los 8 del comparador y los 12 de la paridad.

**Dónde se rompe:** solo prueban lo que se te ocurrió: los dirigidos del sumador probaron la propagación con
`a = 7` (`7 + 1 + 0` pasa) y nunca con `b = 7`, y el error `b(2) and c2` pasó sin ser visto.

**Lo usas en:** <!--usos:caso-dirigido-->[M06](../M06-simulacion-y-validacion/README.md) · [00-sim](../M06-simulacion-y-validacion/00-simulacion-y-testbench.md) · [01-lab](../M06-simulacion-y-validacion/01-lab-casos-dirigidos-y-exhaustivos.md) · [03-lab](../M06-simulacion-y-validacion/03-lab-testbench-de-un-diseno-ajeno.md) · [01-lab](../M07-buenas-practicas/01-lab-modularidad-y-reutilizacion.md)<!--/usos-->

Relacionado: [barrido exhaustivo](01-diseno-digital.md#barrido-exhaustivo) · [comparación](#comparacion-casos)

<a id="modelo-de-referencia"></a>
### Modelo de referencia

**Qué es:** el cálculo independiente de lo esperado que usa un barrido exhaustivo. No debe repetir el diseño:
si el diseño suma con puertas, el modelo suma con enteros.

**En el curso:** `va + vb + vc` con enteros contra el sumador de puertas (M06-01); en el detector de paridad
(M06-03), un modelo que cuenta unos.

**Dónde se rompe:** si diseño y modelo se hacen igual, se equivocan igual y el barrido pasa.

**Lo usas en:** <!--usos:modelo-de-referencia-->[02-lab](../M01-introduccion-diseno-digital/02-lab-puertas-y-tablas-de-verdad.md) · [03-lab](../M01-introduccion-diseno-digital/03-lab-simplificar-funciones.md) · [M03](../M03-diseno-combinacional/README.md) · [03-lab](../M03-diseno-combinacional/03-lab-comparador-con-proceso.md) · [M06](../M06-simulacion-y-validacion/README.md) · [00-sim](../M06-simulacion-y-validacion/00-simulacion-y-testbench.md) · [01-lab](../M06-simulacion-y-validacion/01-lab-casos-dirigidos-y-exhaustivos.md) · [03-lab](../M06-simulacion-y-validacion/03-lab-testbench-de-un-diseno-ajeno.md) · [01-lab](../M07-buenas-practicas/01-lab-modularidad-y-reutilizacion.md)<!--/usos-->

Relacionado: [barrido exhaustivo](01-diseno-digital.md#barrido-exhaustivo)

<a id="caso-limite"></a>
### Esquinas y casos límite

**Qué es:** los valores extremos y los que cambian de comportamiento: 0, el máximo, todos a 1, un solo 1,
fuera de rango.

**En el curso:** en la paridad de M06-03, `00000000`, `11111111` y un solo 1 en cada posición; en el servo,
`pos 15`, fuera de rango, que satura como 8.

**Dónde se rompe:** en M06-03, de los 130 fallos, 2 son de esquinas (`10000000` y `11111111`): el diseño ignora `d(7)`.

**Lo usas en:** <!--usos:caso-limite-->[00-sim](../M06-simulacion-y-validacion/00-simulacion-y-testbench.md) · [03-lab](../M06-simulacion-y-validacion/03-lab-testbench-de-un-diseno-ajeno.md)<!--/usos-->

Relacionado: [caja negra](#caja-negra)

<a id="cobertura"></a>
### Cobertura

**Qué es:** saber **qué** ha probado un testbench. La forma más sencilla: contar los casos comprobados y
comprobar la cuenta al final, para que un «OK» no pueda salir de un testbench vacío.

**En el curso:** `assert casos = DIRIGIDOS + 256 report "se esperaban … casos y se han probado …"`: 264 en el
comparador (8 + 256), 268 en la paridad (12 + 256).

**Cómo funciona por dentro:** el esqueleto del comparador sin casos da `se esperaban 264 casos y se han probado 0`;
quitar un caso sin actualizar la cuenta da `se esperaban 268 casos y se han probado 267`.

**Dónde se rompe:** sin contar, `paridad8: 0 casos OK` también «pasa». Las herramientas profesionales hacen
**cobertura funcional** (¿he probado alguna vez `a = b`?).

**Lo usas en:** <!--usos:cobertura-->[M06](../M06-simulacion-y-validacion/README.md) · [00-sim](../M06-simulacion-y-validacion/00-simulacion-y-testbench.md) · [01-lab](../M06-simulacion-y-validacion/01-lab-casos-dirigidos-y-exhaustivos.md) · [03-lab](../M06-simulacion-y-validacion/03-lab-testbench-de-un-diseno-ajeno.md)<!--/usos-->

Relacionado: [caso dirigido](#caso-dirigido)

<a id="medir-con-now"></a>
### Medir tiempos con `now`

**Qué es:** `now` es la hora de la simulación, de tipo `time`. Un testbench mide un intervalo apuntando `now`
en un flanco, esperando al siguiente y restando; `time / time` da un entero en la unidad que elijas.

**En el curso:** `subida := now; … ancho := (now - subida) / US;` en el servo de M06-02, con `US = 10 ns`, y
el intermitente de M04-03 (`encendido: 1000 ns`, `periodo: 2000 ns`).

**Cómo funciona por dentro:** con `CICLOS_US = 1`, un «µs» del diseño son 10 ns de simulación: el pulso de
`pos 4` mide 15 000 ns en Surfer y `15 000 / 10 = 1500` µs en el `report`.

**Dónde se rompe:** comparar el número de Surfer con el del `report` sin la escala; medir el primer pulso
justo después de un cambio (hay que esperar dos flancos).

**Lo usas en:** <!--usos:medir-con-now-->[03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md) · [M06](../M06-simulacion-y-validacion/README.md) · [02-lab](../M06-simulacion-y-validacion/02-lab-medir-tiempos.md)<!--/usos-->

Relacionado: [PWM](04-secuencial.md#pwm) · [patrón de fallo](#patron-de-fallo)

<a id="patron-de-fallo"></a>
### Patrón de fallo

**Qué es:** lo que se repite en todos los fallos de una simulación. Mirar **cómo cambia** la diferencia entre
esperado y obtenido al cambiar la entrada dice dónde está el error, a menudo sin leer el código.

**En el curso:** en el servo (M06-02), +1000 constante en todas las posiciones → la base (`MIN_US`); una
diferencia que crece con `pos` → el paso (`PASO_US`); +1 en todas → `<=` en vez de `<`. En el sumador
(M06-01), 16 fallos con `b(2) = 1` y acarreo a la columna 2 → falta `b(2) and c2`. En la paridad (M06-03),
fallan todos los bytes con `d(7) = 1` y solo esos.

**Dónde se rompe:** para ver el patrón hay que ver todos los fallos: simular sin `--assert-level=error`, sabiendo
que entonces el código de salida no sirve.

**Lo usas en:** <!--usos:patron-de-fallo-->[M06](../M06-simulacion-y-validacion/README.md) · [00-sim](../M06-simulacion-y-validacion/00-simulacion-y-testbench.md) · [02-lab](../M06-simulacion-y-validacion/02-lab-medir-tiempos.md) · [03-lab](../M06-simulacion-y-validacion/03-lab-testbench-de-un-diseno-ajeno.md)<!--/usos-->

Relacionado: [`--assert-level=error`](#assert-level)

<a id="caja-negra"></a>
### Caja negra

**Qué es:** probar un diseño sin mirar su código: el testbench se escribe desde la **especificación**, decidiendo
qué casos importan.

**En el curso:** el detector de paridad de 8 bits que entrega otro equipo (M06-03): primero el testbench, y solo
cuando él encuentra el error (`d(7)` ignorado) se abre el código.

**Dónde se rompe:** escribir el testbench mirando el código: se prueban las mismas suposiciones que tiene el
diseño. Y «arreglar» el valor esperado para que pase: el byte 128 sigue mal en la placa.

**Lo usas en:** <!--usos:caja-negra-->[03-lab](../M06-simulacion-y-validacion/03-lab-testbench-de-un-diseno-ajeno.md)<!--/usos-->

Relacionado: [testbench](01-diseno-digital.md#testbench) · [esquinas](#caso-limite)
