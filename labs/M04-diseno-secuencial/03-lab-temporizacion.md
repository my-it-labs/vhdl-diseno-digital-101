# Lab — Temporización con un prescaler

[← Página anterior](02-lab-contador.md) · [Siguiente página →](../M05-maquinas-de-estados/README.md)

En este lab practicas la **temporización contando ciclos** con un LED intermitente (`intermitente`),
en `ejercicios/M04-03-temporizacion/`: un **[prescaler](../glosario/04-secuencial.md#prescaler)** genera un [tick](../glosario/04-secuencial.md#tick) de un ciclo cada milisegundo y
un [contador](../glosario/04-secuencial.md#contador) de milisegundos conmuta el LED cada 500 ms. El [testbench](../glosario/01-diseno-digital.md#testbench) **[mide](../glosario/06-simulacion.md#medir-con-now)** los tiempos con `now`,
usando [generics](../glosario/04-secuencial.md#generic) para escalar el tiempo. Lo rompes usando el tick como [reloj](../glosario/04-secuencial.md#reloj) y olvidando resetear el
divisor, y lo ves parpadear en la [placa virtual](../glosario/01-diseno-digital.md#placa-virtual). Después escribes tú el [PWM](../glosario/04-secuencial.md#pwm) de un servo.

### Objetivo

Comprender qué es la temporización con un prescaler y un tick de habilitación: cómo funciona, cómo
debe ser, cómo se detectan sus debilidades y cómo se mejora.

### Punto de partida

- Codespace del curso abierto, con la terminal en `/workspaces/vhdl-diseno-digital-101`.
- Ejercicio: `ejercicios/M04-03-temporizacion/`, con `intermitente.vhd`, `intermitente_tb.vhd` y `placa.yaml`.

Deja la carpeta del ejercicio como en el repositorio:

```bash
git checkout -- ejercicios/M04-03-temporizacion
```

Entra en la carpeta del ejercicio:

```bash
cd ejercicios/M04-03-temporizacion
```

### Qué está pasando

Un circuito digital no tiene `wait for 500 ms`: solo tiene un reloj. Cualquier tiempo, el parpadeo de
un LED, el refresco de un [display](../glosario/03-combinacional.md#display-7-segmentos), el antirrebote de un botón o los 20 ms del pulso de un servo, se
fabrica **contando ciclos** de ese reloj. A 50 MHz, medio segundo son 25 000 000 de ciclos. En vez de
un contador gigante, se parte en dos: un **divisor** (prescaler) que da un tick de un ciclo cada
milisegundo y un contador de milisegundos que avanza solo cuando hay tick.

| En un circuito real | En este lab |
|---------------------|-------------|
| El cristal de 50 MHz de la placa | `clk`, 20 ns de periodo |
| «Ciclos por milisegundo» del reloj | Generic `CICLOS_MS`: 50 000 de verdad, 10 en el testbench |
| El tiempo que debe estar el LED encendido | Generic `MEDIO_PERIODO_MS`: 500 de verdad, 5 en el testbench |
| La base de tiempos (1 ms) | `tick_ms`: un ciclo a 1 cada `CICLOS_MS` ciclos. Un **[enable](../glosario/04-secuencial.md#enable)**, no un reloj |
| El LED | `led`, que cambia cada `MEDIO_PERIODO_MS` ticks |

Los generics permiten **escalar el tiempo**: el mismo VHDL, con `CICLOS_MS = 10`, hace que un «ms» dure
10 ciclos (200 ns) y la simulación termina en microsegundos en lugar de segundos.

### 1 — Leer el testbench: medir con `now`

Abre [`intermitente_tb.vhd`](../../ejercicios/M04-03-temporizacion/intermitente_tb.vhd). Fija la escala
y monta el diseño con otros generics:

```vhdl
constant T_CLK  : time     := 20 ns;      -- periodo del reloj (50 MHz)
constant CICLOS : positive := 10;         -- CICLOS_MS del diseño en este testbench
constant MEDIO  : positive := 5;          -- MEDIO_PERIODO_MS del diseño en este testbench
constant MS     : time     := CICLOS * T_CLK;   -- lo que dura un "ms" del diseño: 200 ns
...
dut: entity work.intermitente
  generic map (CICLOS_MS => CICLOS, MEDIO_PERIODO_MS => MEDIO)
```

No compara valores en flancos: **mide tiempos**. Apunta `now` en un flanco del LED, espera al
siguiente y resta:

```vhdl
subida := now;
wait until falling_edge(led);
comprobar("parpadeo " & to_string(i) & ", encendido", now - subida, MEDIO * MS);   -- 1000 ns
wait until rising_edge(led);
comprobar("parpadeo " & to_string(i) & ", periodo", now - subida, 2 * MEDIO * MS); -- 2000 ns
```

Además mide lo que tarda el LED en encenderse después de soltar el reset, al arrancar y tras un reset
pulsado a mitad de un milisegundo (a los 7,5 ciclos): tiene que ser siempre 5 «ms» (1000 ns).

### 2 — Leer el diseño

Abre [`intermitente.vhd`](../../ejercicios/M04-03-temporizacion/intermitente.vhd). Son dos procesos con
el **mismo reloj**:

```vhdl
-- 1) Divisor: cuenta ciclos de 0 a CICLOS_MS - 1 y genera un tick de UN ciclo al dar la vuelta.
divisor: process (clk)
begin
  if rising_edge(clk) then
    tick_ms <= '0';                       -- por defecto, sin tick
    if rst = '1' then
      div <= 0;
    elsif div = CICLOS_MS - 1 then
      div     <= 0;
      tick_ms <= '1';                     -- ha pasado un milisegundo
    else
      div <= div + 1;
    end if;
  end if;
end process divisor;

-- 2) Contador de ms: solo avanza en los ciclos en que tick_ms = '1' (enable).
contador_ms: process (clk)
begin
  if rising_edge(clk) then
    if rst = '1' then
      ms     <= 0;
      estado <= '0';
    elsif tick_ms = '1' then
      if ms = MEDIO_PERIODO_MS - 1 then
        ms     <= 0;
        estado <= not estado;             -- conmuta el LED
      else
        ms <= ms + 1;
      end if;
    end if;
  end if;
end process contador_ms;
```

`tick_ms <= '0'` al principio y `tick_ms <= '1'` más abajo: en un proceso, si una señal se asigna dos
veces, **gana la última**. Así el tick vale 1 justo en el ciclo en que el divisor da la vuelta, y 0 en
todos los demás.

### 3 — Simular

GHDL no crea la carpeta de trabajo:

```bash
mkdir -p build
```

Analiza `intermitente.vhd` y `intermitente_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build intermitente.vhd intermitente_tb.vhd
```

Elabora `intermitente_tb`:

```bash
ghdl -e --std=08 --workdir=build intermitente_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build intermitente_tb --assert-level=error --wave=build/wave.ghw
echo $?   # 0 = todo bien
```

Fichas: [`ghdl -a`](../comandos-lab.md#ghdl-a) · [`ghdl -e`](../comandos-lab.md#ghdl-e) · [`ghdl -r`](../comandos-lab.md#ghdl-r).

**Resultado esperado:**

```text
intermitente_tb.vhd:41:7:@1090ns:(report note): arranque, primer encendido: 1000 ns
intermitente_tb.vhd:41:7:@2090ns:(report note): parpadeo 1, encendido: 1000 ns
intermitente_tb.vhd:41:7:@3090ns:(report note): parpadeo 1, periodo: 2000 ns
intermitente_tb.vhd:41:7:@4090ns:(report note): parpadeo 2, encendido: 1000 ns
intermitente_tb.vhd:41:7:@5090ns:(report note): parpadeo 2, periodo: 2000 ns
intermitente_tb.vhd:41:7:@6270ns:(report note): tras un reset, primer encendido: 1000 ns
intermitente_tb.vhd:74:5:@6290ns:(report note): intermitente: todo OK
0
```

**Cómo se lee:** con `CICLOS_MS = 10` y `MEDIO_PERIODO_MS = 5`, el LED está 5 × 10 = 50 ciclos
encendido (1000 ns) y otros 50 apagado: periodo de 2000 ns. Con los [valores por defecto](../glosario/03-combinacional.md#valor-por-defecto) (50 000 y 500)
serían 25 000 000 de ciclos: 500 ms. **El VHDL no cambia; solo los números.**

### 4 — Ver en las ondas que `tick_ms` es un enable

Abre `build/wave.ghw` en [Surfer](../glosario/01-diseno-digital.md#surfer) ([abrir](../surfer.md#abrir)). En **Scopes**, despliega `intermitente_tb`
y haz clic en `dut` para ver las [señales internas](../glosario/02-lenguaje-vhdl.md#senal-interna) del diseño. Añade `clk`, `rst`, `div`, `tick_ms`, `ms`
y `led` ([añadir señales](../surfer.md#anadir-senales)); pon `div` y `ms` en **Unsigned**
([formato](../surfer.md#formato-bus)).

**Resultado esperado:** `div` cuenta 0…9 una y otra vez; `tick_ms` es una **aguja**: vale 1 durante un
solo ciclo (20 ns) cada 10 ciclos (200 ns), no una onda cuadrada. `ms` avanza 0…4 una vez por tick, y
`led` cambia cuando `ms` da la vuelta. Pon el cursor ([cursores](../surfer.md#cursores)) en el flanco de
`clk` en que `tick_ms` vale 1: en ese mismo flanco, `ms` sube. El contador de ms no reacciona a que
`tick_ms` cambie: **lo lee** en el flanco de `clk`.

### 5 — Romper: usar el tick como reloj

La tentación: «el contador de ms solo tiene que avanzar cuando hay tick, así que uso el tick como su
reloj». En `intermitente.vhd`, cambia el principio del proceso `contador_ms` por este (la lista de
sensibilidad, el `rising_edge` y el `elsif`):

```vhdl
  contador_ms: process (tick_ms)
  begin
    if rising_edge(tick_ms) then            -- tick_ms usado como RELOJ
      if rst = '1' then
        ms     <= 0;
        estado <= '0';
      else
```

Reanaliza, elabora y simula:

```bash
ghdl -a --std=08 --workdir=build intermitente.vhd intermitente_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build intermitente_tb
```

```bash
ghdl -r --std=08 --workdir=build intermitente_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
intermitente_tb.vhd:37:7:@1070ns:(assertion error): arranque, primer encendido: se esperaba 1000 ns (5 ms), pero se mide 980 ns
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

Para ver todo lo que pasa, simula otra vez **sin** `--assert-level=error` ([GHDL](../glosario/01-diseno-digital.md#ghdl) avisa y sigue):

```bash
# Simula sin parar en el primer error, solo para ver todos los casos
ghdl -r --std=08 --workdir=build intermitente_tb
echo $?
```

```text
intermitente_tb.vhd:37:7:@1070ns:(assertion error): arranque, primer encendido: se esperaba 1000 ns (5 ms), pero se mide 980 ns
intermitente_tb.vhd:41:7:@1070ns:(report note): arranque, primer encendido: 980 ns
intermitente_tb.vhd:41:7:@2070ns:(report note): parpadeo 1, encendido: 1000 ns
intermitente_tb.vhd:41:7:@3070ns:(report note): parpadeo 1, periodo: 2000 ns
intermitente_tb.vhd:41:7:@4070ns:(report note): parpadeo 2, encendido: 1000 ns
intermitente_tb.vhd:41:7:@5070ns:(report note): parpadeo 2, periodo: 2000 ns
intermitente_tb.vhd:37:7:@7230ns:(assertion error): tras un reset, primer encendido: se esperaba 1000 ns (5 ms), pero se mide 1980 ns
intermitente_tb.vhd:41:7:@7230ns:(report note): tras un reset, primer encendido: 1980 ns
intermitente_tb.vhd:74:5:@7250ns:(report note): intermitente: todo OK
0
```

**Cómo se lee:** el parpadeo, en sí, sale bien (1000 y 2000 ns): por eso la idea parece buena. Pero:

- El primer encendido llega **un ciclo antes** (980 ns): el contador ya no espera al siguiente flanco
  de `clk` para leer el tick; reacciona en cuanto `tick_ms` sube. Ahora hay [dos relojes](../glosario/04-secuencial.md#reloj-derivado) con fases distintas.
- **El reset ya no funciona**: el contador de ms solo mira `rst` cuando sube `tick_ms`, y mientras
  `rst` vale 1 el divisor está parado y no da ticks. Tras el reset, el LED tarda 1980 ns en vez de 1000.
- Sin `--assert-level=error` sale `intermitente: todo OK` y código 0 aunque haya dos errores: siempre
  con `--assert-level=error`.

En hardware es peor que en la simulación: `tick_ms` sale de un [flip-flop](../glosario/04-secuencial.md#flip-flop-d) y llegaría a los flip-flops
del contador por la lógica normal del chip, no por la red de reloj, con un retraso distinto del de
`clk`. El [análisis de tiempos](../glosario/04-secuencial.md#analisis-de-tiempos) de la herramienta no puede garantizar los dos dominios a la vez y los
fallos dependen de la temperatura o del rutado: simular no es [emular](../glosario/01-diseno-digital.md#simular-no-es-emular). La [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) lo muestra: con esta
versión, `ghdl --synth` escribe un `always @(posedge tick_ms)` al lado de los `always @(posedge clk)`.
**Un solo reloj; los tiempos se hacen con enables.** Recupera el diseño:

```bash
# Recupera intermitente.vhd del repositorio
git checkout -- intermitente.vhd
```

### 6 — Romper: olvidar resetear el divisor

Ahora el reset solo en el contador de ms. En el proceso `divisor`, cambia las tres líneas del reset y
el `elsif` por una sola:

```vhdl
      if div = CICLOS_MS - 1 then             -- SIN reset del divisor
```

Reanaliza, elabora y simula:

```bash
ghdl -a --std=08 --workdir=build intermitente.vhd intermitente_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build intermitente_tb
```

```bash
ghdl -r --std=08 --workdir=build intermitente_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
intermitente_tb.vhd:37:7:@1010ns:(assertion error): arranque, primer encendido: se esperaba 1000 ns (5 ms), pero se mide 920 ns
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** mientras `rst` vale 1, el divisor sigue contando. Al soltar el reset, el primer «ms»
ya va por la mitad, y el LED se enciende 4 ciclos antes (920 ns). Sin `--assert-level=error`, el reset
a mitad de un ms da 820 ns: depende de **cuándo** se pulse el botón. En un LED no se nota; en un
temporizador de seguridad o en un protocolo serie, el primer bit saldría corto. Todo lo que guarda
estado se resetea. Recupera el diseño:

```bash
# Recupera intermitente.vhd del repositorio
git checkout -- intermitente.vhd
```

### 7 — Verlo parpadear en la placa virtual

El `placa.yaml` usa los generics para que el LED cambie más o menos una vez por segundo real:

```yaml
genericos: { CICLOS_MS: 20, MEDIO_PERIODO_MS: 500 }
reloj: { senal: clk, periodo_ns: 20 }
ns_por_paso: 8000                       # cada paso simula 400 ciclos (20 "ms" del diseño)
pasos_por_segundo: 25                   # 25 x 20 "ms" = 500 "ms" por segundo real: un cambio por segundo
```

```bash
# Desde la raíz del repositorio (ficha: scripts/placa.sh)
cd /workspaces/vhdl-diseno-digital-101
scripts/placa.sh ejercicios/M04-03-temporizacion
```

Ficha: [`scripts/placa.sh`](../comandos-lab.md#placa-sh) · Hoja: [`placa.yaml`](../placa-virtual.md#placa-yaml).

**Resultado esperado** (última línea):

```text
     0.00ns INFO     cocotb.intermitente                Placa virtual de 'intermitente' en http://localhost:8080  (Ctrl+C para parar)
```

Abre **PUERTOS** (PORTS) → 8080 → **Abrir en el navegador**. El LED `led` cambia cada 200 µs de tiempo simulado
(500 «ms» de 20 ciclos de 20 ns): en el **Osciloscopio** se ve una onda cuadrada con flancos en
200 µs, 400 µs, 600 µs… En tiempo real, el LED cambia aproximadamente cada segundo; si la máquina
va justa, algo más despacio, porque la placa simula cada ciclo. Mantén pulsado **rst**: el LED se apaga
y, al soltarlo, tarda lo mismo en volver a encenderse. `Ctrl+C` para terminar.

## Comprueba tu entendimiento

**El tick dura un ciclo**
En Surfer, pon el cursor en una subida de `tick_ms` y después en su bajada.
→ 20 ns: un ciclo de reloj, cada 200 ns.

**La escala con generics**
Mira el `generic map` del testbench y el `genericos:` de `placa.yaml`.
→ Los dos montan el mismo `intermitente.vhd`; solo cambian `CICLOS_MS` (10 y 20) frente al 50 000 por defecto.

**Un solo reloj**
Busca `rising_edge` en `intermitente.vhd`.
→ Aparece dos veces y las dos son `rising_edge(clk)`.

## Investiga

¿Cuántos flip-flops cuesta medio segundo a 50 MHz? Sintetiza con los generics por defecto y mira el
ancho de cada [registro](../glosario/04-secuencial.md#registro).

Analiza `intermitente.vhd`:

```bash
ghdl -a --std=08 --workdir=build intermitente.vhd
```

Sintetiza `intermitente` a Verilog:

```bash
ghdl --synth --std=08 --workdir=build --out=verilog intermitente > build/intermitente.v
```

Celdas con su ancho en bits:

```bash
yosys -q -p "read_verilog build/intermitente.v; proc; opt; clean -purge; tee -o /dev/stdout stat -width" | grep '\$'
```

**Resultado esperado:**

```text
     $add_32                         2
     $and_1                          1
     $eq_16                          1
     $eq_9                           1
     $mux_1                          1
     $mux_9                          1
     $not_1                          1
     $reduce_or_2                    1
     $sdff_1                         1
     $sdff_16                        1
     $sdffe_1                        1
     $sdffe_9                        1
```

Los registros son `$sdff_16` (el divisor: 0…49 999 cabe en 16 bits), `$sdffe_9` (los ms: 0…499, 9 bits,
con enable: el tick), `$sdff_1` (el tick) y `$sdffe_1` (el LED): 27 flip-flops para medio segundo. El
`natural range` de cada señal decide cuántos bits salen.

## Experimenta

**Predice** antes de simular: si en el testbench cambias `MEDIO` de 5 a 3, ¿qué tiempos medirá y
pasará? Cambia la constante y simula con los comandos del paso 3.

```text
intermitente_tb.vhd:41:7:@690ns:(report note): arranque, primer encendido: 600 ns
intermitente_tb.vhd:41:7:@1290ns:(report note): parpadeo 1, encendido: 600 ns
intermitente_tb.vhd:41:7:@1890ns:(report note): parpadeo 1, periodo: 1200 ns
intermitente_tb.vhd:41:7:@2490ns:(report note): parpadeo 2, encendido: 600 ns
intermitente_tb.vhd:41:7:@3090ns:(report note): parpadeo 2, periodo: 1200 ns
intermitente_tb.vhd:41:7:@3870ns:(report note): tras un reset, primer encendido: 600 ns
intermitente_tb.vhd:74:5:@3890ns:(report note): intermitente: todo OK
0
```

3 × 10 ciclos × 20 ns = 600 ns encendido y 1200 ns de periodo. El testbench calcula lo esperado con
los mismos generics que le pasa al diseño, así que pasa: cambiar el tiempo es cambiar un número.
Vuelve a dejar `MEDIO` en 5.

## Constrúyelo tú: tu propio PWM para un servo

**Qué está pasando:** un servo de modelismo se controla con un pulso que se repite cada **20 ms**; la
posición la marca el **ancho** del pulso, de 1 ms (un extremo) a 2 ms (el otro). Es la misma idea que
el LED, con tres piezas: un divisor que da un tick cada **microsegundo**, un contador de µs que va de 0
a 19 999 (el periodo) y un **[comparador](../glosario/03-combinacional.md#comparador)** que pone `pwm` a 1 mientras la cuenta no ha llegado al ancho.
El contador siempre cuenta igual; la posición `pos` (0 a 8) solo mueve el umbral. El esqueleto trae
las constantes y el divisor ya escritos; tú escribes el resto.

```text
pwm  ___|‾‾‾‾|________________________________|‾‾‾‾|_____
        <ancho>                                         ancho = 1000 + pos × 125 µs (pos 0..8)
        <------------- periodo: 20 000 µs ------->
```

**Cómo se trabaja en cada paso:**

1. Lees para qué es el paso y qué hace el bloque.
2. Copias el bloque y lo pegas en el fichero, **debajo del comentario de ese paso** (`-- --- PASO N …`), en lugar de la línea `-- (pega aquí el bloque del paso N)`.
3. Guardas y vuelves a simular con los mismos comandos. La salida cambia paso a paso: cada vez fallan menos casos.

### 1 — Abrir el esqueleto y simularlo tal cual

**Para qué:** ver qué mide la especificación antes de escribir nada.

**Qué ocurre:** abres [`construye/M04-03-temporizacion/servo.vhd`](../../construye/M04-03-temporizacion/servo.vhd).
Arriba están las constantes (`PERIODO_US`, `MIN_US`, `PASO_US`), las señales `div`, `tick_us`, `cuenta`
y `ancho`, y el divisor del paso 1, ya escrito (igual que el del LED, con un tick por µs). El testbench
[`servo_tb.vhd`](../../construye/M04-03-temporizacion/servo_tb.vhd) usa `CICLOS_US = 1` (un «µs» = un
ciclo de 10 ns) y **mide** con `now` el ancho y el periodo de un pulso para varias posiciones. Un
proceso vigilante para la simulación si `pwm` no da pulsos. Lo simulas sin tocar nada.

Desde la raíz del repositorio, entra en la carpeta de la pieza:

```bash
cd /workspaces/vhdl-diseno-digital-101/construye/M04-03-temporizacion
mkdir -p build
```

Analiza `servo.vhd` y `servo_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build servo.vhd servo_tb.vhd
```

Elabora `servo_tb`:

```bash
ghdl -e --std=08 --workdir=build servo_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build servo_tb --assert-level=error --wave=build/wave.ghw
```

**Resultado esperado:**

```text
servo_tb.vhd:38:5:@5ms:(assertion failure): se esperaba un pulso de pwm cada 20000 us, pero en 25 periodos no han llegado los 18 pulsos de la prueba: pwm vale U
ghdl:error: assertion failed
ghdl:error: simulation failed
```

**Cómo se lee:** a los 5 ms simulados (25 periodos de 20 000 «µs» de 10 ns), el vigilante ve que no ha
llegado ningún pulso: `pwm` no tiene quien la asigne y vale `U`.

### 2 — El contador de microsegundos

**Para qué:** la base del periodo: una cuenta de 0 a 19 999 que avanza un paso por µs.

**Qué ocurre:** un proceso igual que el divisor, pero que solo avanza cuando `tick_us = '1'`: el tick
es su enable.

Pega debajo de `-- --- PASO 2`:

```vhdl
  -- 2) Contador de microsegundos: 0, 1, ... 19999, 0, 1, ...  (un periodo de 20 ms)
  contador: process (clk)
  begin
    if rising_edge(clk) then                  -- el mismo reloj que el divisor
      if rst = '1' then
        cuenta <= 0;
      elsif tick_us = '1' then                -- avanza solo cuando ha pasado un µs
        if cuenta = PERIODO_US - 1 then
          cuenta <= 0;                        -- fin del periodo: vuelta a 0
        else
          cuenta <= cuenta + 1;
        end if;
      end if;
    end if;
  end process contador;
```

**Resultado esperado** (igual que antes):

```text
servo_tb.vhd:38:5:@5ms:(assertion failure): se esperaba un pulso de pwm cada 20000 us, pero en 25 periodos no han llegado los 18 pulsos de la prueba: pwm vale U
ghdl:error: assertion failed
ghdl:error: simulation failed
```

**Cómo se lee:** el contador ya cuenta (en Surfer, `dut` → `cuenta`, en **Unsigned**, sube de 0 a
19 999 y vuelve a 0 cada 200 µs simulados), pero `pwm` sigue sin asignar.

### 3 — El ancho del pulso según la posición

**Para qué:** convertir la posición en un ancho en µs: 1000 + `pos` × 125, y como máximo el de `pos = 8`.

**Qué ocurre:** una [asignación concurrente](../glosario/02-lenguaje-vhdl.md#asignacion-concurrente) condicional. `to_integer(pos)` convierte el `unsigned` en
número para multiplicarlo.

Pega debajo de `-- --- PASO 3`:

```vhdl
  -- 3) Ancho del pulso según la posición (combinacional)
  --    pos 0 -> 1000 us, pos 4 -> 1500 us, pos 8 -> 2000 us; más de 8, como 8
  ancho <= MIN_US + to_integer(pos) * PASO_US when pos <= 8 else
           MIN_US + 8 * PASO_US;
```

**Resultado esperado** (igual que antes):

```text
servo_tb.vhd:38:5:@5ms:(assertion failure): se esperaba un pulso de pwm cada 20000 us, pero en 25 periodos no han llegado los 18 pulsos de la prueba: pwm vale U
ghdl:error: assertion failed
ghdl:error: simulation failed
```

**Cómo se lee:** el umbral ya existe, pero nadie lo compara con la cuenta: `pwm` sigue en `U`.

### 4 — El comparador

**Para qué:** generar el pulso: `pwm` a 1 mientras la cuenta no ha llegado al ancho.

**Qué ocurre:** una sola asignación concurrente. Al principio del periodo (`cuenta = 0`) `pwm` sube; al
llegar a `ancho`, baja; al volver la cuenta a 0, sube otra vez.

Pega debajo de `-- --- PASO 4`:

```vhdl
  -- 4) Comparador: la salida está a '1' mientras la cuenta no ha llegado al ancho
  pwm <= '1' when cuenta < ancho else '0';
```

**Resultado esperado:**

```text
servo_tb.vhd:66:7:@600035ns:(report note): pos 0: ancho 1000 us, periodo 20000 us
servo_tb.vhd:66:7:@1200035ns:(report note): pos 4: ancho 1500 us, periodo 20000 us
servo_tb.vhd:66:7:@1800035ns:(report note): pos 8: ancho 2000 us, periodo 20000 us
servo_tb.vhd:66:7:@2400035ns:(report note): pos 1: ancho 1125 us, periodo 20000 us
servo_tb.vhd:66:7:@3000035ns:(report note): pos 7: ancho 1875 us, periodo 20000 us
servo_tb.vhd:66:7:@3600035ns:(report note): pos 15: ancho 2000 us, periodo 20000 us
servo_tb.vhd:82:5:@3600035ns:(report note): servo: todo OK
```

**Cómo se lee:** cada línea es una medida real del testbench: el ancho sigue la posición y el periodo
es siempre 20 000 µs. `pos = 15` se queda en 2000 µs por el límite del paso 3. En la placa
(`scripts/placa.sh construye/M04-03-temporizacion`, desde la raíz) el brazo del servo se mueve al cambiar
los interruptores de `pos`.

### 5 — Decide tú: la base del ancho

**Para qué:** ver cómo delata el testbench un error de una constante, como el que tuvo de verdad quien
escribió este diseño (puso 2000 de base en vez de `MIN_US`).

**Qué ocurre:** **predice** antes qué medirá el testbench. Cambias `MIN_US : natural := 1_000;` por
`MIN_US : natural := 2_000;`, arriba de la arquitectura, y simulas.

**Resultado esperado** (líneas que cambian):

```text
servo_tb.vhd:61:7:@600035ns:(assertion error): pos 0: se esperaba ancho 1000 us y periodo 20000 us, pero se mide ancho 2000 us y periodo 20000 us
ghdl:error: assertion failed
ghdl:error: simulation failed
```

Con `--assert-level=error` se para en la primera posición. Para ver todas, simula una vez sin esa
opción (GHDL avisa y sigue):

```bash
# Solo para ver todas las posiciones: sin parar en el primer error
ghdl -r --std=08 --workdir=build servo_tb
```

```text
servo_tb.vhd:61:7:@600035ns:(assertion error): pos 0: se esperaba ancho 1000 us y periodo 20000 us, pero se mide ancho 2000 us y periodo 20000 us
servo_tb.vhd:66:7:@600035ns:(report note): pos 0: ancho 2000 us, periodo 20000 us
servo_tb.vhd:61:7:@1200035ns:(assertion error): pos 4: se esperaba ancho 1500 us y periodo 20000 us, pero se mide ancho 2500 us y periodo 20000 us
servo_tb.vhd:66:7:@1200035ns:(report note): pos 4: ancho 2500 us, periodo 20000 us
servo_tb.vhd:61:7:@1800035ns:(assertion error): pos 8: se esperaba ancho 2000 us y periodo 20000 us, pero se mide ancho 3000 us y periodo 20000 us
servo_tb.vhd:66:7:@1800035ns:(report note): pos 8: ancho 3000 us, periodo 20000 us
servo_tb.vhd:61:7:@2400035ns:(assertion error): pos 1: se esperaba ancho 1125 us y periodo 20000 us, pero se mide ancho 2125 us y periodo 20000 us
servo_tb.vhd:66:7:@2400035ns:(report note): pos 1: ancho 2125 us, periodo 20000 us
servo_tb.vhd:61:7:@3000035ns:(assertion error): pos 7: se esperaba ancho 1875 us y periodo 20000 us, pero se mide ancho 2875 us y periodo 20000 us
servo_tb.vhd:66:7:@3000035ns:(report note): pos 7: ancho 2875 us, periodo 20000 us
servo_tb.vhd:61:7:@3600035ns:(assertion error): pos 15: se esperaba ancho 2000 us y periodo 20000 us, pero se mide ancho 3000 us y periodo 20000 us
servo_tb.vhd:66:7:@3600035ns:(report note): pos 15: ancho 3000 us, periodo 20000 us
servo_tb.vhd:82:5:@3600035ns:(report note): servo: todo OK
0
```

**Cómo se lee:** «se esperaba 1000, se mide 2000», «1500 / 2500», «2000 / 3000»: una diferencia
**constante** de +1000 µs en todas las posiciones apunta a la base, no a la pendiente. (Y, sin
`--assert-level=error`, el testbench acaba con `servo: todo OK` y código 0 a pesar de los errores.) Por eso los mensajes dicen esperado **y** obtenido.
Vuelve a dejar `MIN_US : natural := 1_000;`.

## Reto

### 1 — Otro reloj, mismo parpadeo

**La situación:** el diseño pasa a una placa con un reloj de **100 MHz** (10 ns). Un compañero cambia
en el testbench `T_CLK` a 10 ns, ve `intermitente: todo OK` y da el cambio por terminado.

**Qué haces:** en `ejercicios/M04-03-temporizacion/intermitente_tb.vhd`, cambia `T_CLK` a `10 ns` y
simula. Después busca qué otro número hay que cambiar para que el LED vuelva a estar encendido
1000 ns, como con el reloj de 50 MHz.

**Pistas:** mira cómo calcula el testbench `MS` y qué tiempos imprime. El VHDL del diseño no se toca.

**Lo que buscas:** que el testbench mida de nuevo 1000 ns de encendido y 2000 ns de periodo con el
reloj de 10 ns.

<details>
<summary>Ver solución</summary>

Solo con `T_CLK := 10 ns`:

```text
intermitente_tb.vhd:41:7:@545ns:(report note): arranque, primer encendido: 500 ns
intermitente_tb.vhd:41:7:@1045ns:(report note): parpadeo 1, encendido: 500 ns
intermitente_tb.vhd:41:7:@1545ns:(report note): parpadeo 1, periodo: 1000 ns
intermitente_tb.vhd:41:7:@2045ns:(report note): parpadeo 2, encendido: 500 ns
intermitente_tb.vhd:41:7:@2545ns:(report note): parpadeo 2, periodo: 1000 ns
intermitente_tb.vhd:41:7:@3135ns:(report note): tras un reset, primer encendido: 500 ns
intermitente_tb.vhd:74:5:@3145ns:(report note): intermitente: todo OK
0
```

Pasa, pero el LED parpadea **el doble de rápido**: el testbench comprueba «5 ms del diseño» y un ms del
diseño son `CICLOS` ciclos, que ahora duran la mitad. Con el reloj al doble hay que contar el doble de
ciclos por ms: `CICLOS := 20`.

```vhdl
  constant T_CLK  : time     := 10 ns;      -- periodo del reloj (100 MHz)
  constant CICLOS : positive := 20;         -- CICLOS_MS del diseño en este testbench
```

```text
intermitente_tb.vhd:41:7:@1045ns:(report note): arranque, primer encendido: 1000 ns
intermitente_tb.vhd:41:7:@2045ns:(report note): parpadeo 1, encendido: 1000 ns
intermitente_tb.vhd:41:7:@3045ns:(report note): parpadeo 1, periodo: 2000 ns
intermitente_tb.vhd:41:7:@4045ns:(report note): parpadeo 2, encendido: 1000 ns
intermitente_tb.vhd:41:7:@5045ns:(report note): parpadeo 2, periodo: 2000 ns
intermitente_tb.vhd:41:7:@6135ns:(report note): tras un reset, primer encendido: 1000 ns
intermitente_tb.vhd:74:5:@6145ns:(report note): intermitente: todo OK
0
```

En la placa real sería `CICLOS_MS => 100_000` en lugar de 50 000. **La regla:** el diseño cuenta
ciclos, no segundos; si cambia el reloj, cambia el número de ciclos (el generic), no el VHDL, y un
testbench que pasa no dice nada si lo que comprueba no es lo que importa.

</details>

## Errores frecuentes

| Síntoma | Causa probable | Cómo arreglarlo |
|---------|----------------|-----------------|
| El primer encendido llega un ciclo antes y el reset no hace nada | `rising_edge(tick_ms)`: el tick usado como reloj | `rising_edge(clk)` y `elsif tick_ms = '1' then` |
| El primer ms tras un reset es más corto | El divisor no se resetea | `if rst = '1' then div <= 0;` en el divisor |
| La simulación tarda muchísimo | Generics por defecto: 25 000 000 de ciclos | `generic map (CICLOS_MS => 10, …)` en el testbench |
| `tick_ms` está a 1 siempre | Falta `tick_ms <= '0';` al principio del proceso | Asignación por defecto antes del `if` |
| La placa parpadea más despacio de lo esperado | La máquina no llega a los pasos por segundo pedidos | Normal; o bajar `CICLOS_MS` en `placa.yaml` |
| En «Constrúyelo tú», se para a los 5 ms con `pwm vale U` | Falta el comparador (paso 4) | Pegarlo debajo de `-- --- PASO 4` |
| `pwm vale 0` en el vigilante | `ancho` a 0: falta el bloque del paso 3 | Pegarlo debajo de `-- --- PASO 3` |

## Conclusiones

### Qué es la temporización con prescaler

Fabricar tiempos contando ciclos de un único reloj: un divisor da un tick de un ciclo cada cierto
tiempo (1 ms, 1 µs) y otros contadores avanzan cuando hay tick. El tick es un enable, no un reloj.

```text
clk ──► divisor (CICLOS_MS) ──tick_ms──► contador de ms (MEDIO_PERIODO_MS) ──► led
         └──────────────── todos con rising_edge(clk) ─────────────────┘
```

### Cómo debe ser

| Requisito | En el lab |
|-----------|-----------|
| Un solo reloj: todos los procesos con `rising_edge(clk)` | Divisor y contador de ms; divisor, contador y comparador del servo |
| El tick dura un ciclo | 20 ns cada 200 ns en Surfer |
| Todo lo que guarda estado se resetea | Primer encendido a 1000 ns también tras un reset a mitad |
| Tiempos como generics, escalados en el testbench y la placa | `CICLOS_MS` = 50 000, 10 y 20, con el mismo VHDL |
| El testbench mide con `now` | Encendido 1000 ns, periodo 2000 ns; servo de 1000 a 2000 µs |

### Dónde se rompe y cómo lo has detectado

| Fallo | Cómo lo has visto | Qué provoca |
|-------|-------------------|-------------|
| `rising_edge(tick_ms)` | 980 ns al arrancar, 1980 ns tras un reset | Dos relojes; el reset no actúa; en hardware, fallos de tiempos |
| Divisor sin reset | 920 ns al arrancar, 820 ns tras un reset | El primer ms depende de cuándo se pulse el reset |
| Base del ancho mal (servo) | +1000 µs constante en todas las posiciones | El servo nunca llega a un extremo |
| Cambiar el reloj sin cambiar el generic | El testbench pasa y el LED va al doble | Tiempos reales distintos de los previstos |

### Cómo se perfecciona

Un diseño real tiene una sola base de tiempos (un tick de 1 µs o de 1 ms) que comparten todos los
módulos, con los ciclos calculados a partir de la frecuencia del reloj (`CICLOS_MS = F_RELOJ / 1000`)
para que cambiar de placa sea cambiar un generic. Y cada tiempo lo garantiza un testbench que lo mide.

### En una frase

> 🔑 El tiempo se fabrica contando ciclos de un único reloj: el prescaler da un tick de un ciclo y el tick es un enable, nunca un reloj.
