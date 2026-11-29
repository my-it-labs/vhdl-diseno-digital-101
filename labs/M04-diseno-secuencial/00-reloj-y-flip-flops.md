# Reloj, flip-flops y diseño síncrono

[← Página anterior](README.md) · [Siguiente página →](01-lab-registro.md)

Hasta ahora, cada salida dependía solo de las entradas de ese instante: un circuito **combinacional**
no recuerda nada. Para contar, esperar medio segundo o recordar una tecla, el circuito necesita
**memoria**, y la memoria de un circuito digital la marca un **[reloj](../glosario/04-secuencial.md#reloj)**. Esta página explica qué es el
reloj, qué es un [flip-flop](../glosario/04-secuencial.md#flip-flop-d) y por qué en un [diseño síncrono](../glosario/04-secuencial.md#diseno-sincrono) todo se lee en el flanco. Los ejemplos
están en [`ejercicios/M04-00-reloj-y-flip-flops/`](../../ejercicios/M04-00-reloj-y-flip-flops/).

## La señal de reloj

El reloj (`clk`) es una señal cuadrada que sube y baja siempre al mismo ritmo. No transporta datos:
marca **cuándo** se mira el resto de señales.

```text
        ┌───┐   ┌───┐   ┌───┐   ┌───┐
clk  ───┘   └───┘   └───┘   └───┘   └───
        ↑       ↑       ↑       ↑          ↑ = flanco de subida
        <-- T -->                          T = periodo
```

| Término | Qué es | Ejemplo |
|---------|--------|---------|
| **Periodo** (`T`) | Tiempo entre dos [flancos de subida](../glosario/04-secuencial.md#flanco-de-subida) | 20 ns |
| **Frecuencia** (`f = 1/T`) | Flancos de subida por segundo | 1 / 20 ns = 50 MHz |
| **Flanco de subida** | El instante en que `clk` pasa de `'0'` a `'1'` | `rising_edge(clk)` |
| **Flanco de bajada** | El instante en que pasa de `'1'` a `'0'` | `falling_edge(clk)` |
| **Ciclo** | Lo que pasa entre dos flancos de subida | 1 ciclo = 20 ns a 50 MHz |

En una placa real, el reloj sale de un **cristal de cuarzo** externo (preciso y estable, p. ej. de
50 MHz) o de un **oscilador interno** de la FPGA (más barato, menos preciso). Dentro de la FPGA, un
**PLL** puede multiplicar o dividir esa frecuencia para fabricar otros relojes. En el curso no hay placa:
el reloj lo genera el [testbench](../glosario/01-diseno-digital.md#testbench) con una línea, o la [placa virtual](../placa-virtual.md) con `reloj:`
en su `placa.yaml`.

## El flip-flop D: un bit de memoria

Un **flip-flop D** guarda un bit. Tiene una entrada de dato `d`, el reloj `clk` y una salida `q`.
En cada **flanco de subida** de `clk`, `q` copia lo que vale `d` en ese instante. El resto del tiempo,
`q` no cambia aunque `d` cambie.

```text
        ┌───┐   ┌───┐   ┌───┐   ┌───┐
clk  ───┘   └───┘   └───┘   └───┘   └───
           ┌─┐ ┌───────────┐
d    ──────┘ └─┘           └────────────     d baja y sube entre flancos: da igual
        ┌───────┐       ┌───────┐
q    ───┘       └───────┘       └───────     q solo cambia en los ↑ (copia d de ese instante)
        ↑       ↑       ↑       ↑
```

En VHDL, el flip-flop D es esto ([`ffd.vhd`](../../ejercicios/M04-00-reloj-y-flip-flops/ffd.vhd)):

```vhdl
process (clk)                   -- despierta con cada cambio de clk...
begin
  if rising_edge(clk) then      -- ...pero solo hace algo en el flanco de subida
    q <= d;
  end if;
end process;
```

Si `q` no se asigna en un flanco (porque no se cumple un `if` interior), **conserva** su valor:
esa es la memoria.

## Registro: N flip-flops que comparten reloj

Un **[registro](../glosario/04-secuencial.md#registro)** son N flip-flops con el mismo reloj, uno por bit. Lo que en VHDL es una señal de
`std_logic_vector(3 downto 0)` asignada dentro de `rising_edge` es, en el circuito, 4 flip-flops.

> [!IMPORTANT]
> **Todo lo que se asigna dentro de `if rising_edge(clk)` son flip-flops.** No es «una variable que
> se actualiza»: es hardware que guarda el valor hasta el siguiente flanco. VHDL describe hardware,
> no un programa.

## Reset y enable

Dos entradas de control casi siempre acompañan a un registro:

| Control | Qué hace | En VHDL |
|---------|----------|---------|
| **Reset** (`rst`) | Pone el registro a un valor conocido (normalmente 0) | `if rst = '1' then q <= (others => '0');` |
| **[Enable](../glosario/04-secuencial.md#enable)** (`en`) | Decide si en este flanco se carga o se mantiene | `elsif en = '1' then q <= d;` |

El reset puede ser **síncrono** o **asíncrono**:

| | Síncrono | Asíncrono |
|---|----------|-----------|
| Cuándo actúa | Solo en el flanco de reloj | En cuanto `rst` vale 1, sin esperar al reloj |
| [Lista de sensibilidad](../glosario/03-combinacional.md#lista-de-sensibilidad) | `process (clk)` | `process (clk, rst)` |
| Estructura | `if rising_edge(clk) then if rst = '1' …` | `if rst = '1' then … elsif rising_edge(clk) then …` |
| En el curso | **El que se usa** | Se prueba en un reto de [M04-01](01-lab-registro.md) |

```vhdl
-- Reset SÍNCRONO (el del curso): rst se mira dentro del flanco
process (clk)
begin
  if rising_edge(clk) then
    if rst = '1' then
      q <= (others => '0');
    elsif en = '1' then
      q <= d;
    end if;
  end if;
end process;
```

## `process (clk)` y `rising_edge`: despertar frente a filtrar

Son dos cosas distintas y las dos hacen falta:

| Pieza | Qué hace |
|-------|----------|
| `process (clk)` | La **lista de sensibilidad** **despierta** al proceso cada vez que `clk` cambia: al subir **y** al bajar |
| `if rising_edge(clk)` | **Filtra**: de todas esas veces, solo deja pasar el flanco de subida |

Sin el `if rising_edge`, el proceso haría su trabajo en los dos flancos (y la [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) ni siquiera
lo convierte en flip-flops: sale un [latch](../glosario/03-combinacional.md#latch)). Lo verás romperse en [M04-01](01-lab-registro.md).

> [!WARNING]
> **`not rising_edge(clk)` no es el flanco de bajada.** Es «cualquier momento que no sea un flanco de
> subida». El flanco de bajada es `falling_edge(clk)`.

`rising_edge(clk)` es verdadero cuando `clk` acaba de cambiar **de `'0'` a `'1'`**. `std_logic` tiene
[9 valores](../glosario/02-lenguaje-vhdl.md#std-logic) (`'U'`, `'X'`, `'0'`, `'1'`, `'Z'`, `'W'`, `'L'`, `'H'`, `'-'`), así que no todo cambio que
termina en `'1'` es un flanco de subida: un paso de `'U'` (sin inicializar) a `'0'` no es un flanco de
nada. Por eso el reloj del testbench se declara con valor inicial:

```vhdl
signal clk : std_logic := '0';               -- SIN ":= '0'", clk empieza en 'U'
clk <= not clk after T / 2 when not fin;     -- y not 'U' = 'U': el reloj nunca oscila
```

## Diseño síncrono: un solo reloj, todo se lee en el flanco

La regla que hace que un [circuito secuencial](../glosario/01-diseno-digital.md#combinacional-secuencial) sea predecible:

1. **Un solo reloj** para todo el diseño.
2. Todos los flip-flops cambian **a la vez**, en el flanco de subida.
3. **Nadie reacciona al cambio de otra señal**: entre flancos, las señales se mueven como quieran;
   lo que cuenta es lo que valen **en el flanco**, cuando se leen.

```text
          flanco         flanco         flanco
            ↑              ↑              ↑
            │ los flip-flops│ cambian aquí │
            │ ── la lógica combinacional calcula el siguiente valor ── │
```

Entre dos flancos, la lógica combinacional (sumadores, [comparadores](../glosario/03-combinacional.md#comparador), [multiplexores](../glosario/03-combinacional.md#multiplexor)) calcula «lo que
habrá que guardar»; en el flanco, los flip-flops lo guardan. Un periodo de reloj tiene que ser lo
bastante largo para que esa lógica termine de calcular: eso es lo que comprueba, en una FPGA real,
el **[análisis de tiempos](../glosario/04-secuencial.md#analisis-de-tiempos)** (timing) de la herramienta de síntesis.

## Temporización básica: el tiempo se fabrica contando

En un diseño síncrono no hay `wait for 500 ms` (eso solo existe en simulación, en el testbench).
Para que algo dure un tiempo, **se cuentan ciclos de reloj**:

| Quiero | Reloj | Ciclos que hay que contar |
|--------|-------|---------------------------|
| 1 µs | 50 MHz (20 ns) | 50 |
| 1 ms | 50 MHz | 50 000 |
| 500 ms | 50 MHz | 25 000 000 |

Contar 25 millones con un solo [contador](../glosario/04-secuencial.md#contador) funciona, pero lo habitual es partirlo: un **[prescaler](../glosario/04-secuencial.md#prescaler)**
(divisor) cuenta ciclos y da un **[tick](../glosario/04-secuencial.md#tick)** de un ciclo cada milisegundo; otro contador cuenta ticks.

```text
clk      ┌┐┌┐┌┐┌┐┌┐┌┐┌┐┌┐┌┐┌┐┌┐┌┐┌┐┌┐┌┐┌┐┌┐┌┐┌┐┌┐
         ┘└┘└┘└┘└┘└┘└┘└┘└┘└┘└┘└┘└┘└┘└┘└┘└┘└┘└┘└┘└
cuenta    0 1 2 3 4 0 1 2 3 4 0 1 2 3 4 0 1 2 3 4     prescaler con N = 5
tick     ________┌─┐_______┌─┐_______┌─┐_______┌─┐   un ciclo a '1' cada 5 ciclos
```

`tick` **no es un reloj nuevo**: es un **enable**. El contador de milisegundos sigue usando `clk` y
pregunta, en cada flanco, si `tick` vale 1:

```vhdl
if rising_edge(clk) then        -- SIEMPRE el mismo reloj
  if tick = '1' then            -- tick es una condición, no un reloj
    ms <= ms + 1;
  end if;
end if;
```

> [!CAUTION]
> **Nunca `rising_edge(tick)`.** Usar una señal generada por la lógica como reloj crea un [segundo reloj](../glosario/04-secuencial.md#reloj-derivado)
> que llega más tarde que el primero, por otro camino del chip. En simulación «casi» funciona; en
> hardware es fuente de fallos que no se ven en la simulación. Lo pruebas en [M04-03](03-lab-temporizacion.md).

Los tiempos del diseño se escriben como **[generics](../glosario/04-secuencial.md#generic)** (`CICLOS_MS : positive := 50_000`). En el
testbench o en la [placa virtual](../glosario/01-diseno-digital.md#placa-virtual) se les da un valor pequeño para no simular millones de ciclos: el
VHDL no cambia, solo la escala.

## Qué viene en los labs

| Página | Qué se practica |
|--------|-----------------|
| [M04-01 — Flip-flops y registros](01-lab-registro.md) | Un registro de 4 bits con reset y enable; el reloj que nunca oscila; un [registro de desplazamiento](../glosario/04-secuencial.md#registro-de-desplazamiento) |
| [M04-02 — Contador](02-lab-contador.md) | Un contador de 4 bits que [desborda](../glosario/04-secuencial.md#desbordamiento) solo; un contador de décadas con salida para encadenar |
| [M04-03 — Temporización con un prescaler](03-lab-temporizacion.md) | Un LED intermitente con tick de 1 ms; el [PWM](../glosario/04-secuencial.md#pwm) de un servo |
