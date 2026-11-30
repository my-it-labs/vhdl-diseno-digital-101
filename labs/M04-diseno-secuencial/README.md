# M04 — Diseño secuencial

[← Página anterior](../M03-diseno-combinacional/03-lab-comparador-con-proceso.md) · [Siguiente página →](00-reloj-y-flip-flops.md)

Un [circuito combinacional](../glosario/01-diseno-digital.md#combinacional-secuencial) responde al momento, pero no recuerda nada. Este módulo añade la memoria:
**señales de [reloj](../glosario/04-secuencial.md#reloj)**, **[flip-flops](../glosario/04-secuencial.md#flip-flop-d)**, **[registros](../glosario/04-secuencial.md#registro)**, **[contadores](../glosario/04-secuencial.md#contador)** y la **temporización básica**. Con
un único reloj y unos pocos flip-flops se guarda un dato, se cuenta y se fabrica cualquier tiempo,
desde un microsegundo hasta medio segundo. Es lo que hace falta para el LED que parpadea, el [PWM](../glosario/04-secuencial.md#pwm) de un
servo o la [máquina de estados](../glosario/05-maquinas-de-estados.md#maquina-de-estados) del módulo siguiente.

## Qué aprenderás

- Describir en VHDL un flip-flop y un registro con `process (clk)` y `rising_edge`, con [reset síncrono](../glosario/04-secuencial.md#reset-sincrono) y [enable](../glosario/04-secuencial.md#enable).
- Leer en las ondas que una salida registrada solo cambia en el [flanco de subida](../glosario/04-secuencial.md#flanco-de-subida).
- Escribir contadores que dan la vuelta solos o en el valor que tú decidas, y encadenarlos.
- Fabricar tiempos contando ciclos con un [prescaler](../glosario/04-secuencial.md#prescaler) y un [tick](../glosario/04-secuencial.md#tick) de habilitación, sin crear relojes nuevos.
- Escalar los tiempos con [generics](../glosario/04-secuencial.md#generic) para simular en microsegundos lo que en la placa dura segundos.
- Reconocer las trampas típicas: el reloj que nunca oscila, el proceso sin `rising_edge`, el `rising_edge(tick)`.

## Teoría

La teoría completa (reloj, flip-flop D, reset y enable, `rising_edge`, [diseño síncrono](../glosario/04-secuencial.md#diseno-sincrono) y prescaler)
está en [00 — Reloj, flip-flops y diseño síncrono](00-reloj-y-flip-flops.md). Aquí va un bloque por
lab: lo justo del concepto, una demostración corta con los ejemplos de
[`ejercicios/M04-00-reloj-y-flip-flops/`](../../ejercicios/M04-00-reloj-y-flip-flops/) y la pregunta
que abre el lab.

Las demostraciones se ejecutan en el Codespace del curso, desde la carpeta de los ejemplos:

```bash
# Carpeta de los ejemplos del módulo
cd ejercicios/M04-00-reloj-y-flip-flops
# GHDL no crea la carpeta de trabajo
mkdir -p build
```

### Bloque 1 — Flip-flops y registros

Un **flip-flop D** guarda un bit: en cada flanco de subida de `clk`, `q` copia `d`; el resto del
tiempo, `q` no se mueve. En VHDL, todo lo que se asigna dentro de `if rising_edge(clk)` es un flip-flop.

**Qué se demuestra:** que `q` solo mira `d` en el flanco, aunque `d` cambie varias veces entre dos
flancos. El [testbench](../glosario/01-diseno-digital.md#testbench) [`ffd_tb.vhd`](../../ejercicios/M04-00-reloj-y-flip-flops/ffd_tb.vhd) mueve `d`
en mitad del ciclo (en 10, 12 y 13 ns, entre los flancos de 5 y 15 ns) e informa 1 ns después de cada
flanco.

Analiza `ffd.vhd` y `ffd_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build ffd.vhd ffd_tb.vhd
```

Elabora `ffd_tb`:

```bash
ghdl -e --std=08 --workdir=build ffd_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build ffd_tb --assert-level=error --wave=build/ffd.ghw
echo $?
```

Fichas: [`ghdl -a`](../comandos-lab.md#ghdl-a) · [`ghdl -e`](../comandos-lab.md#ghdl-e) · [`ghdl -r`](../comandos-lab.md#ghdl-r).

**Resultado:**

```text
ffd_tb.vhd:27:7:@6ns:(report note): 1 ns después del flanco: d=1 q=1
ffd_tb.vhd:27:7:@16ns:(report note): 1 ns después del flanco: d=0 q=0
ffd_tb.vhd:27:7:@26ns:(report note): 1 ns después del flanco: d=1 q=1
ffd_tb.vhd:27:7:@36ns:(report note): 1 ns después del flanco: d=1 q=1
ffd_tb.vhd:44:5:@46ns:(report note): ffd: 4 flancos OK
0
```

**Cómo se lee:** en el flanco de 15 ns, `d` había bajado, subido y vuelto a bajar en los 10 ns
anteriores; `q` se queda con lo que valía `d` **en el flanco** (`0`). Lo de entre medias no existe
para el flip-flop. En [Surfer](../glosario/01-diseno-digital.md#surfer) ([abrir las ondas](../surfer.md#abrir)), `build/ffd.ghw` con `clk`, `d` y
`q` lo enseña: `d` tiene tres cambios entre 10 y 13 ns y `q` ninguno.

**La pregunta que abre el lab:** un flip-flop copia en **todos** los flancos. ¿Cómo guardas 4 bits y
decides tú en qué flanco se cargan y en cuál se mantienen? ¿Y qué pasa si el reloj del testbench no
llega a oscilar?

→ **Ahora tú: [M04-01 — Flip-flops y registros](01-lab-registro.md).**

### Bloque 2 — Contadores

Un **contador** es un registro que, en cada flanco, guarda su propio valor más uno. El caso más
pequeño es un solo flip-flop que se guarda a sí mismo negado (`r <= not r`): un contador de 1 bit que
hace 0, 1, 0, 1…

**Qué se demuestra:** que un flip-flop realimentado ya cuenta, y que su salida va a la mitad de
frecuencia que el reloj. Diseño: [`conmuta.vhd`](../../ejercicios/M04-00-reloj-y-flip-flops/conmuta.vhd).

Analiza `conmuta.vhd` y `conmuta_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build conmuta.vhd conmuta_tb.vhd
```

Elabora `conmuta_tb`:

```bash
ghdl -e --std=08 --workdir=build conmuta_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build conmuta_tb --assert-level=error --wave=build/conmuta.ghw
echo $?
```

**Resultado:**

```text
conmuta_tb.vhd:25:7:@6ns:(report note): flanco: rst=1 q=0
conmuta_tb.vhd:25:7:@16ns:(report note): flanco: rst=0 q=1
conmuta_tb.vhd:25:7:@26ns:(report note): flanco: rst=0 q=0
conmuta_tb.vhd:25:7:@36ns:(report note): flanco: rst=0 q=1
conmuta_tb.vhd:25:7:@46ns:(report note): flanco: rst=0 q=0
conmuta_tb.vhd:56:5:@56ns:(report note): conmuta: 5 flancos OK
0
```

**Cómo se lee:** con `rst = 1`, el primer flanco pone `q` a 0; después, cada flanco invierte `q`. El
reloj tiene periodo de 10 ns y `q`, de 20 ns: un contador de 1 bit es un **divisor de frecuencia
entre 2**.

**La pregunta que abre el lab:** con 4 flip-flops y un sumador, ¿qué viene después de 15? ¿Y cómo
haces que un contador pare de contar sin parar el reloj?

→ **Ahora tú: [M04-02 — Contador](02-lab-contador.md).**

### Bloque 3 — Temporización básica

Para que algo dure un tiempo, se **cuentan ciclos**. Un **prescaler** cuenta de 0 a N-1 y da un
**tick**: un ciclo a 1 cada N ciclos. El tick es un **enable** para otro contador, no un reloj nuevo.

**Qué se demuestra:** el prescaler de [`prescaler.vhd`](../../ejercicios/M04-00-reloj-y-flip-flops/prescaler.vhd)
con `N = 5` y un reloj de 50 MHz (20 ns). El testbench mide cada tick con `now`.

Analiza `prescaler.vhd` y `prescaler_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build prescaler.vhd prescaler_tb.vhd
```

Elabora `prescaler_tb`:

```bash
ghdl -e --std=08 --workdir=build prescaler_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build prescaler_tb --assert-level=error --wave=build/prescaler.ghw
echo $?
```

**Resultado:**

```text
prescaler_tb.vhd:30:7:@150ns:(report note): tick 1: sube en 130 ns y dura 20 ns
prescaler_tb.vhd:30:7:@250ns:(report note): tick 2: sube en 230 ns y dura 20 ns
prescaler_tb.vhd:30:7:@350ns:(report note): tick 3: sube en 330 ns y dura 20 ns
prescaler_tb.vhd:46:5:@370ns:(report note): prescaler: un tick de 20 ns cada 100 ns OK
0
```

**Cómo se lee:** cada tick dura **exactamente un ciclo** (20 ns) y llega cada 5 ciclos (100 ns). Es
un «ahora sí» de un ciclo, no una señal cuadrada: si otro contador lo usa como enable, avanza una vez
cada 100 ns con el mismo reloj que todo lo demás.

**La pregunta que abre el lab:** a 50 MHz, ¿cuántos ciclos son 500 ms? ¿Cómo lo simulas sin esperar
25 millones de ciclos? ¿Y qué pasa si alguien usa el tick como reloj?

→ **Ahora tú: [M04-03 — Temporización con un prescaler](03-lab-temporizacion.md).**

> [!NOTE]
> Los tres bloques repiten la misma idea: **un solo reloj; los tiempos se hacen con enables**. El
> flip-flop guarda en el flanco, el contador guarda «lo de antes más uno» y el prescaler decide en
> qué flancos toca avanzar.

## Páginas

<!-- gen:paginas -->
| # | Página | Qué hay |
|---|--------|---------|
| 00 | [Reloj, flip-flops y diseño síncrono](00-reloj-y-flip-flops.md) | El reloj, el flanco, el flip-flop D, reset y enable, y por qué todo se lee en el flanco |
| 01 | [Lab — Flip-flops y registros](01-lab-registro.md) | Un registro de 4 bits con reset y enable: rising_edge, memoria y el reloj que nunca oscila; escribes tú un [registro de desplazamiento](../glosario/04-secuencial.md#registro-de-desplazamiento) |
| 02 | [Lab — Contador](02-lab-contador.md) | Un contador binario de 4 bits con reset y enable que [desborda](../glosario/04-secuencial.md#desbordamiento) solo; escribes tú un contador de décadas (0 a 9) |
| 03 | [Lab — Temporización con un prescaler](03-lab-temporizacion.md) | Un LED intermitente con divisor y tick de habilitación, escalado con un generic; escribes tú el PWM de un servo |

→ Empieza por **[00 — Reloj, flip-flops y diseño síncrono](00-reloj-y-flip-flops.md)**.
<!-- /gen:paginas -->

## Conclusiones del módulo

### Qué es el diseño secuencial

Un circuito con memoria: flip-flops que guardan su valor de un flanco al siguiente y lógica
combinacional que calcula, entre flancos, lo que guardarán después. Con un reloj y esas dos piezas
salen el registro, el contador y el prescaler.

### Cómo debe ser

| Requisito | Dónde se ha visto |
|-----------|-------------------|
| Un solo reloj y todo dentro de `if rising_edge(clk)` | Registro, contador, intermitente y servo |
| Reset síncrono que lleva a un estado conocido en cualquier momento | Testbenches de M04-01, M04-02 y M04-03 (reset en mitad de la cuenta) |
| Enable para decidir cuándo se carga o se cuenta | `en` del registro y del contador; `tick_ms` y `tick_us` |
| Tipos con el tamaño justo (`unsigned(3 downto 0)`, `natural range`) | M04-02: un `integer` sin range son 32 flip-flops |
| Tiempos como generics, escalables en el testbench y en la placa | `CICLOS_MS`, `CICLOS_US` |
| El reloj del testbench con valor inicial | `signal clk : std_logic := '0';` |

### Dónde se rompe

| Fallo | Qué provoca | Cómo se detecta |
|-------|-------------|-----------------|
| `clk` sin valor inicial | El reloj nunca oscila; la simulación acaba sin mensajes y con 0 | Falta el `report` final del testbench |
| Proceso sin `rising_edge` | Cambia también en el flanco de bajada; la [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) saca un [latch](../glosario/03-combinacional.md#latch) | El testbench mira `q` en el flanco de bajada |
| `rising_edge(tick)` | Un [segundo reloj](../glosario/04-secuencial.md#reloj-derivado); el reset deja de funcionar | El testbench mide el arranque tras un reset |
| Divisor sin reset | El primer milisegundo tras un reset es más corto | El testbench mide el primer encendido |

### En una frase

> 🔑 En un diseño síncrono todo se lee en el flanco de un único reloj, y el tiempo se fabrica contando ciclos con enables.
