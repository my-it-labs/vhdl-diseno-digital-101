# M06 — Simulación y validación

[← Página anterior](../M05-maquinas-de-estados/01-lab-cerradura.md) · [Siguiente página →](00-simulacion-y-testbench.md)

Sin FPGA, el [testbench](../glosario/01-diseno-digital.md#testbench) es lo único que dice si un diseño funciona. En los módulos anteriores lo has usado
como especificación de cada diseño; en este aprendes a **escribirlo bien**: que se compruebe solo, que pruebe
los casos que tocan (los que eliges y todos los demás), que mida tiempos y que, cuando falle, su mensaje te
lleve hasta el error. Es la parte del temario de introducción a la simulación, testbench, casos de prueba,
interpretación de resultados y detección de errores.

## Qué aprenderás

- Leer y escribir un [testbench autocomprobado](../glosario/06-simulacion.md#testbench-autocomprobado): estímulos, `assert` con esperado y obtenido, `--assert-level=error`.
- Combinar [casos dirigidos](../glosario/06-simulacion.md#caso-dirigido) (elegidos con una razón) con un [barrido exhaustivo](../glosario/01-diseno-digital.md#barrido-exhaustivo) contra un [modelo de referencia](../glosario/06-simulacion.md#modelo-de-referencia), y contar los casos para que un testbench vacío no pueda pasar.
- Medir anchos y periodos con `now` y comprobarlos a mano con los cursores de [Surfer](../glosario/01-diseno-digital.md#surfer).
- Interpretar el [patrón de los fallos](../glosario/06-simulacion.md#patron-de-fallo) (constante, creciente, solo en un extremo) para saber qué parte del diseño está mal.
- Probar un diseño que no has escrito desde su especificación, encontrar su error y arreglarlo en el diseño, no en el test.

## Teoría

La simulación salta de [evento](../glosario/06-simulacion.md#simulacion-por-eventos) en evento y el tiempo solo avanza con `wait`; las ondas son una grabación. Un
testbench es una entidad sin puertos que [instancia](../glosario/07-buenas-practicas.md#instancia) el diseño, le aplica casos y comprueba las salidas con
`assert … report … severity error`. Todo eso está en [Simulación y testbench](00-simulacion-y-testbench.md).
Debajo, un bloque por lab: la idea justa, una demostración corta y la pregunta que abre el lab.

> [!NOTE]
> **Testbench que pasa ≠ diseño correcto.** Un testbench pasa si ninguno de sus `assert` falla. Si no prueba
> el caso que falla, o si se simula sin `--assert-level=error`, pasa igual. Este módulo va de que «OK»
> signifique algo.

### Casos dirigidos y exhaustivos

Los **casos dirigidos** se escriben a mano, cada uno con su resultado esperado al lado: documentan qué
quieres comprobar y, si fallan, el mensaje se entiende a la primera. Cuando las combinaciones de entrada son
pocas, se pueden escribir todas a mano: eso ya es una prueba exhaustiva.

**Demostración.** Las demos del módulo están en `ejercicios/M06-00-demos/`. El testbench del sumador completo
escribe a mano las 8 filas de su [tabla de verdad](../glosario/01-diseno-digital.md#tabla-de-verdad) (3 entradas de 1 bit, 2³ = 8 casos).

Carpeta de las demos del módulo:

```bash
cd ejercicios/M06-00-demos
mkdir -p build
```

Analiza `semisumador.vhd`, `sumador_completo.vhd` y `sumador_completo_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build semisumador.vhd sumador_completo.vhd sumador_completo_tb.vhd
```

Elabora `sumador_completo_tb`:

```bash
ghdl -e --std=08 --workdir=build sumador_completo_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build sumador_completo_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

```text
sumador_completo_tb.vhd:43:5:@90ns:(report note): sumador_completo: 8 casos OK
simulation finished @90ns
0
```

Ocho casos de 10 ns, más el `wait for T` final: `@90ns`. Cada caso lleva su comentario legible
(`-- 0 + 1 + 1 = 2   10`): la tabla de verdad entera está en el testbench, a la vista.

La pregunta que abre el lab: un sumador de **3 bits** tiene 7 bits de entrada, es decir, 128 combinaciones.
¿Las escribes a mano? Y si eliges solo unas cuantas, ¿cómo sabes que no te has dejado la que falla?

→ **Ahora tú: [M06-01 — Casos dirigidos y exhaustivos](01-lab-casos-dirigidos-y-exhaustivos.md)**: lees un testbench
en dos fases (15 dirigidos y 128 exhaustivos contra un modelo), le metes un error que los dirigidos no ven y
escribes tú el testbench de un [comparador](../glosario/03-combinacional.md#comparador) de 4 bits.

### Medir tiempos

En un diseño secuencial lo que importa a menudo es **cuánto dura** algo. El testbench lo [mide](../glosario/06-simulacion.md#medir-con-now) como un
osciloscopio: espera un flanco (`wait until rising_edge(…)`), mira la hora de la simulación con `now`, espera
el siguiente y resta. `time / time` da un número entero.

**Demostración.** `medir_reloj_tb.vhd` no tiene diseño: fabrica un [reloj](../glosario/04-secuencial.md#reloj) de 10 ns y mide su propio periodo.

En la carpeta de las demos: analiza `medir_reloj_tb.vhd`.

```bash
ghdl -a --std=08 --workdir=build medir_reloj_tb.vhd
```

Elabora `medir_reloj_tb`:

```bash
ghdl -e --std=08 --workdir=build medir_reloj_tb
```

Simula:

```bash
ghdl -r --std=08 --workdir=build medir_reloj_tb --assert-level=error
echo $?
```

```text
medir_reloj_tb.vhd:28:5:@15ns:(report note): subida en 5000000 fs, bajada en 10000000 fs, siguiente subida en 15000000 fs
medir_reloj_tb.vhd:30:5:@15ns:(report note): nivel alto: 5 ns, periodo: 10 ns
medir_reloj_tb.vhd:38:5:@15ns:(report note): medir_reloj: OK
0
```

| Lo que se ve | Qué significa |
|--------------|---------------|
| `5000000 fs` | `now` escrito tal cual sale en femtosegundos, la resolución de [GHDL](../glosario/01-diseno-digital.md#ghdl): 5 ns |
| `(bajada - subida) / 1 ns` = 5 | Dividir un tiempo entre otro da un entero en la unidad que elijas |
| Sin `simulation finished` | El testbench para el reloj (`fin <= true`) y, sin eventos pendientes, la simulación acaba sola |

La pregunta que abre el lab: si un servo debe dar un pulso de 1000 µs y el testbench mide 2000, ¿dónde está
el error? ¿Y si en otra posición mide 2500 donde esperaba 1500?

→ **Ahora tú: [M06-02 — Medir tiempos e interpretar resultados](02-lab-medir-tiempos.md)**: mides el [PWM](../glosario/04-secuencial.md#pwm) de un
servo, compruebas una medida con los cursores de Surfer y lees el patrón de los fallos de varios errores.

### Detectar errores: que el fallo cuente

Un `assert … severity error` que falla escribe un mensaje, pero GHDL, por defecto, **sigue** simulando y
termina con código 0. Solo con `--assert-level=error` para y devuelve 1. La diferencia decide si un script o
una integración continua ve el error.

**Demostración.** En el sumador completo de las demos se cambia `cout <= c1 or c2;` por `cout <= c1 and c2;`
y se simula dos veces, sin la opción y con ella.

En la carpeta de las demos, con el error metido en `sumador_completo.vhd`:

```bash
ghdl -a --std=08 --workdir=build semisumador.vhd sumador_completo.vhd sumador_completo_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build sumador_completo_tb
```

Sin `--assert-level=error`:

```bash
ghdl -r --std=08 --workdir=build sumador_completo_tb
echo $?
```

Con `--assert-level=error`:

```bash
ghdl -r --std=08 --workdir=build sumador_completo_tb --assert-level=error
echo $?
```

```text
sumador_completo_tb.vhd:25:7:@40ns:(assertion error): a=0 b=1 cin=1: se esperaba 10, pero el circuito da 00
sumador_completo_tb.vhd:25:7:@60ns:(assertion error): a=1 b=0 cin=1: se esperaba 10, pero el circuito da 00
sumador_completo_tb.vhd:25:7:@70ns:(assertion error): a=1 b=1 cin=0: se esperaba 10, pero el circuito da 00
sumador_completo_tb.vhd:25:7:@80ns:(assertion error): a=1 b=1 cin=1: se esperaba 11, pero el circuito da 01
sumador_completo_tb.vhd:43:5:@90ns:(report note): sumador_completo: 8 casos OK
simulation finished @90ns
0
sumador_completo_tb.vhd:25:7:@40ns:(assertion error): a=0 b=1 cin=1: se esperaba 10, pero el circuito da 00
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

Sin la opción: cuatro fallos, «8 casos OK» y 0. Con ella: para en el primero y sale con 1. Y aun con la
opción, el testbench solo caza lo que prueba. El diseño se deja como estaba con
`git checkout -- sumador_completo.vhd`.

La pregunta que abre el lab: te entregan un bloque de otro equipo con su especificación y te dicen que
funciona. ¿Qué testbench escribes para fiarte, sin leer su código?

→ **Ahora tú: [M06-03 — Testbench de un diseño ajeno](03-lab-testbench-de-un-diseno-ajeno.md)**: escribes desde
cero el testbench de un detector de paridad de 8 bits, encuentras su error con el mensaje del `assert` y solo
entonces lo arreglas.

## Páginas

<!-- gen:paginas -->
| # | Página | Qué hay |
|---|--------|---------|
| 00 | [Simulación y testbench](00-simulacion-y-testbench.md) | Simulación por eventos, tiempo y deltas, estructura de un testbench, [assert](../glosario/06-simulacion.md#assert), report y --assert-level |
| 01 | [Lab — Casos dirigidos y exhaustivos](01-lab-casos-dirigidos-y-exhaustivos.md) | El testbench de un sumador de 3 bits en dos fases (casos escritos a mano y 128 casos contra un modelo); escribes tú el barrido exhaustivo de un comparador |
| 02 | [Lab — Medir tiempos e interpretar resultados](02-lab-medir-tiempos.md) | Un testbench que mide ancho y periodo de un PWM con now; interpretas un fallo de +1000 µs y lo confirmas con los cursores de Surfer |
| 03 | [Lab — Testbench de un diseño ajeno](03-lab-testbench-de-un-diseno-ajeno.md) | Escribes desde cero el testbench de un detector de paridad que te entregan con una especificación, y encuentras su error |

→ Empieza por **[00 — Simulación y testbench](00-simulacion-y-testbench.md)**.
<!-- /gen:paginas -->


## Conclusiones del módulo

### Qué es validar un diseño en simulación

Escribir un testbench que aplica los casos que importan, compara cada salida con lo que dice la
especificación y avisa con un mensaje que dice esperado y obtenido. Se simula con `--assert-level=error`
para que un fallo sea un fallo, y se cuentan los casos para que un «OK» no pueda salir de un testbench vacío.

### Cómo debe ser un buen testbench

| Requisito | Dónde lo has visto |
|-----------|--------------------|
| Autocomprobado, con `assert` y esperado/obtenido | Los tres labs |
| Dirigidos con una razón + exhaustivo contra un modelo si cabe | Sumador (15 + 128), comparador (8 + 256), paridad (12 + 256) |
| Mide tiempos con `now` en las unidades de la especificación | Servo: 1500 µs, no 15 000 ns |
| [Cobertura](../glosario/06-simulacion.md#cobertura) comprobada | `se esperaban 264 casos y se han probado 0` |
| Escrito desde la especificación, no desde el código | Detector de paridad |

### Dónde se rompe

| Fallo | Cómo se detecta |
|-------|-----------------|
| Simular sin `--assert-level=error` | Hay `assertion error` y el [código de salida](../glosario/06-simulacion.md#assert-level) es 0 |
| Solo casos dirigidos | Un error en una combinación que no se te ocurrió (`1 + 7`, `d(7)`) pasa sin ser visto |
| «Arreglar» el testbench para que pase | El testbench deja de ser la especificación |
| Testbench sin casos | «0 casos OK» |

### En una frase

> 🔑 Un testbench vale lo que prueba: casos elegidos y exhaustivos, mensajes con esperado y obtenido, `--assert-level=error` y la cuenta de casos al final.
