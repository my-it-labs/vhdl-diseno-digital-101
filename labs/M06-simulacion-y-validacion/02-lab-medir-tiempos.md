# Lab — Medir tiempos e interpretar resultados

[← Página anterior](01-lab-casos-dirigidos-y-exhaustivos.md) · [Siguiente página →](03-lab-testbench-de-un-diseno-ajeno.md)

En este lab practicas la **interpretación de resultados** de un [testbench](../glosario/01-diseno-digital.md#testbench) que **[mide tiempos](../glosario/06-simulacion.md#medir-con-now)**. El ejercicio
es un generador [PWM](../glosario/04-secuencial.md#pwm) para un servo, ya terminado, y un testbench que mide con `now` el ancho y el periodo de
cada pulso (`ejercicios/M06-02-medir-tiempos/`). Compruebas a mano una medida con los cursores de [Surfer](../glosario/01-diseno-digital.md#surfer),
reproduces el error real de un alumno (un pulso 1000 µs más largo) y aprendes a leer qué tipo de error hay
detrás de cada [patrón de fallos](../glosario/06-simulacion.md#patron-de-fallo).

### Objetivo

Comprender qué es medir tiempos en simulación e interpretar sus resultados: cómo funciona, cómo debe ser,
cómo se detectan sus debilidades y cómo se mejora.

### Punto de partida

- Codespace del curso abierto (terminal en `/workspaces/vhdl-diseno-digital-101`).
- Ejercicio: `ejercicios/M06-02-medir-tiempos/`, con el diseño `servo.vhd` (correcto), su testbench
  `servo_tb.vhd` y `placa.yaml`.

Desde la raíz del repositorio: deja la carpeta como viene en el curso.

```bash
git checkout -- ejercicios/M06-02-medir-tiempos
```

Entra en la carpeta del ejercicio:

```bash
cd ejercicios/M06-02-medir-tiempos
```

### Qué está pasando

Un servo de modelismo se mueve según el **ancho** de un pulso que recibe cada **20 ms**: 1000 µs lo lleva a un
extremo, 1500 µs al centro y 2000 µs al otro extremo. El diseño cuenta ciclos de [reloj](../glosario/04-secuencial.md#reloj) para fabricar ese
pulso (el tiempo se fabrica contando), y la entrada `pos` (0..8) elige el ancho: `1000 + pos × 125` µs.

```text
  pwm  ___|‾‾‾‾|________________________________|‾‾‾‾|_____
          <ancho>                                          ancho: 1000 .. 2000 µs
          <------------- periodo: 20 000 µs ------->
```

En un diseño así no basta con «ver que la salida cambia»: lo que importa es **cuánto dura** cada cosa. Un
testbench que mide tiempos hace lo mismo que harías con un osciloscopio en el laboratorio (esperar el
flanco, mirar la hora, esperar el siguiente) pero lo compara con la especificación y lo repite en cada simulación.

| En el laboratorio de electrónica | En este lab |
|-----------------------------------|-------------|
| Osciloscopio con trigger en el [flanco de subida](../glosario/04-secuencial.md#flanco-de-subida) | `wait until rising_edge(pwm)` |
| Leer el tiempo en la pantalla | `now`: la hora de la simulación |
| Cursores para medir un intervalo | Restar dos `now`, o los cursores de Surfer |
| Comparar con la hoja de datos del servo | `assert ancho = esperado_us and periodo = 20_000` |

Para no simular un millón de ciclos por periodo, el testbench usa el [generic](../glosario/04-secuencial.md#generic) `CICLOS_US => 1`: con un reloj de
10 ns, **1 «µs» del diseño dura 10 ns de simulación**. El VHDL del diseño es el mismo; solo cambia el generic.

### 1 — Leer cómo mide el testbench

Abre [`servo_tb.vhd`](../../ejercicios/M06-02-medir-tiempos/servo_tb.vhd). El procedimiento `probar` pone una
posición y mide un pulso completo:

```vhdl
    procedure probar(p : natural; esperado_us : natural) is
      variable subida : time;
      variable ancho, periodo : natural;
    begin
      pos <= to_unsigned(p, 4);
      wait until rising_edge(pwm);         -- deja acabar el periodo en curso
      wait until rising_edge(pwm);         -- este pulso ya usa la nueva posición
      subida := now;
      wait until falling_edge(pwm);
      ancho := (now - subida) / US;        -- time / time = número entero
      wait until rising_edge(pwm);
      periodo := (now - subida) / US;
```

| Pieza | Qué hace |
|-------|----------|
| `wait until rising_edge(pwm)` | Detiene el proceso hasta el siguiente flanco de subida de `pwm`: es el trigger |
| Dos `wait until rising_edge` seguidos | El primero deja terminar el periodo que estaba en curso; el segundo empieza un pulso que ya usa la nueva `pos` |
| `subida := now` | `now` es la hora de la simulación en ese instante, de tipo `time` |
| `(now - subida) / US` | `time` entre `time` da un **número entero**: cuántos «µs» (`US = 10 ns`) han pasado |
| `assert … report … severity error` | Compara con lo esperado, y el mensaje dice lo esperado **y** lo medido |

El testbench prueba seis posiciones: los dos extremos (0 y 8), el centro (4), dos intermedias (1 y 7) y una
[fuera de rango](../glosario/02-lenguaje-vhdl.md#entero-con-rango) (15), que según la especificación se queda en el máximo.

### 2 — Simular

El servo es un diseño secuencial: el testbench genera su reloj (`clk <= not clk after T_CLK / 2 when not fin;`)
y al acabar pone `fin <= true` para pararlo.

GHDL no crea la carpeta de trabajo:

```bash
mkdir -p build
```

Analiza el diseño y después el testbench:

```bash
ghdl -a --std=08 --workdir=build servo.vhd servo_tb.vhd
```

Elabora el testbench:

```bash
ghdl -e --std=08 --workdir=build servo_tb
```

Simula: para con error si un assert falla y graba las ondas.

```bash
ghdl -r --std=08 --workdir=build servo_tb --assert-level=error --wave=build/wave.ghw
echo $?   # 0 = todo bien, 1 = algún assert ha fallado
```

Fichas: [`ghdl -a`](../comandos-lab.md#ghdl-a) · [`ghdl -e`](../comandos-lab.md#ghdl-e) · [`ghdl -r`](../comandos-lab.md#ghdl-r)

**Resultado esperado:**

```text
servo_tb.vhd:55:7:@600035ns:(report note): pos 0: ancho 1000 us, periodo 20000 us
servo_tb.vhd:55:7:@1200035ns:(report note): pos 4: ancho 1500 us, periodo 20000 us
servo_tb.vhd:55:7:@1800035ns:(report note): pos 8: ancho 2000 us, periodo 20000 us
servo_tb.vhd:55:7:@2400035ns:(report note): pos 1: ancho 1125 us, periodo 20000 us
servo_tb.vhd:55:7:@3000035ns:(report note): pos 7: ancho 1875 us, periodo 20000 us
servo_tb.vhd:55:7:@3600035ns:(report note): pos 15: ancho 2000 us, periodo 20000 us
servo_tb.vhd:71:5:@3600035ns:(report note): servo: todo OK
0
```

**Cómo se lee:** cada línea es una medida, y todas coinciden con `1000 + pos × 125` (la 15 se queda en 2000).
Los instantes van de 600 000 ns en 600 000 ns: cada `probar` espera tres flancos de subida, es decir, tres
periodos de 200 000 ns (20 000 «µs» × 10 ns). El `+35 ns` es el arranque: el reset dura 30 ns y el primer
flanco del [contador](../glosario/04-secuencial.md#contador) llega después. La simulación termina sola porque, con el reloj parado, no queda ningún
[evento](../glosario/06-simulacion.md#simulacion-por-eventos) pendiente. Simula 3,6 ms de tiempo simulado y tarda alrededor de un segundo real.

> [!TIP]
> El atajo [`scripts/sim.sh`](../comandos-lab.md#sim-sh) hace lo mismo desde la raíz del repositorio:
>
> ```bash
> # Mismos pasos que a mano, con ghdl -i y ghdl -m
> scripts/sim.sh ejercicios/M06-02-medir-tiempos
> ```

### 3 — Medir a mano con los cursores de Surfer

Ahora compruebas una medida con tus propios ojos: el pulso de la posición 4, que el testbench dice que mide
1500 µs.

```bash
# Abre las ondas en Surfer (o clic en build/wave.ghw en el Explorador)
code build/wave.ghw
```

1. En **Scopes**, haz clic en `servo_tb`; en **Variables**, añade **todas las entradas** del diseño, `clk`,
   `rst` y `pos`, y la salida `pwm` ([añadir señales](../surfer.md#anadir-senales)).
2. `pos` es un bus: clic derecho → **Format** → **Unsigned** ([formato](../surfer.md#formato-bus)).
3. Pulsa **zoom to fit** para ver toda la simulación: `pwm` es una fila de pulsos finos, y `pos` cambia
   seis veces (0, 4, 8, 1, 7, 15).
4. Acércate (rueda con `Ctrl`) a la zona en la que `pos = 4`, entre 600 000 ns y 1 200 000 ns.
5. Pon el [cursor](../surfer.md#cursores) en la subida del pulso que empieza en **1 000 035 ns**, el que ha
   medido el testbench, y después en su bajada.

**Resultado esperado:**

| Cursor en | Tiempo | Qué es |
|-----------|--------|--------|
| Subida del pulso medido | 1 000 035 ns | `subida := now` |
| Bajada | 1 015 035 ns | `falling_edge(pwm)` |
| Siguiente subida | 1 200 035 ns | El instante del `report` de `pos 4` |

**Cómo se lee:** el ancho es 1 015 035 − 1 000 035 = **15 000 ns**, y el periodo, 1 200 035 − 1 000 035 =
**200 000 ns**. Con 10 ns por «µs» del diseño, son **1500 µs** y **20 000 µs**: lo mismo que dice el `report`.
En Surfer lees nanosegundos de simulación; el testbench los divide entre `US` para hablar en las unidades del diseño.

Fíjate también en que el pulso anterior, el que sube en 800 035 ns, ya mide 15 000 ns: `pos` cambió en
600 035 ns y el ancho se recalcula enseguida. El testbench espera un flanco de más por seguridad, para no
medir nunca un periodo que empezó con la posición anterior.

> [!NOTE]
> Medir con el cursor sirve para **entender**; para **garantizar**, lo mide el testbench con `now` y lo
> comprueba con `assert` en cada simulación, en seis posiciones y sin equivocarse al restar.

### 4 — Romper: el error real de la base

Este error lo cometió David al escribir el servo: puso la base del ancho a 2000 en vez de usar la constante
`MIN_US` (1000). En [`servo.vhd`](../../ejercicios/M06-02-medir-tiempos/servo.vhd), sustituye estas líneas:

```vhdl
  ancho <= MIN_US + to_integer(pos) * PASO_US when pos <= 8 else
           MIN_US + 8 * PASO_US;
```

por estas:

```vhdl
  ancho <= 2000 + to_integer(pos) * PASO_US when pos <= 8 else
           2000 + 8 * PASO_US;
```

Reanaliza el diseño y el testbench, y simula:

```bash
ghdl -a --std=08 --workdir=build servo.vhd servo_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build servo_tb
```

```bash
ghdl -r --std=08 --workdir=build servo_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
servo_tb.vhd:50:7:@600035ns:(assertion error): pos 0: se esperaba ancho 1000 us y periodo 20000 us, pero se mide ancho 2000 us y periodo 20000 us
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** el mensaje dice las dos cosas que hacen falta: se esperaba 1000 y se mide 2000. El periodo
está bien (20 000), así que el contador del periodo no tiene la culpa; el problema está en el ancho. Pero
con un solo fallo no sabes aún de qué tipo es el error.

### 5 — Ver todos los fallos y leer el patrón

Para **diagnosticar** quieres ver todas las posiciones, no solo la primera. Simula una vez sin
`--assert-level=error`, sabiendo que así el [código de salida](../glosario/06-simulacion.md#assert-level) es 0 aunque haya fallos:

```bash
# Sin --assert-level=error: GHDL avisa de cada fallo y sigue hasta el final
ghdl -r --std=08 --workdir=build servo_tb
echo $?
```

**Resultado esperado:**

```text
servo_tb.vhd:50:7:@600035ns:(assertion error): pos 0: se esperaba ancho 1000 us y periodo 20000 us, pero se mide ancho 2000 us y periodo 20000 us
servo_tb.vhd:55:7:@600035ns:(report note): pos 0: ancho 2000 us, periodo 20000 us
servo_tb.vhd:50:7:@1200035ns:(assertion error): pos 4: se esperaba ancho 1500 us y periodo 20000 us, pero se mide ancho 2500 us y periodo 20000 us
servo_tb.vhd:55:7:@1200035ns:(report note): pos 4: ancho 2500 us, periodo 20000 us
servo_tb.vhd:50:7:@1800035ns:(assertion error): pos 8: se esperaba ancho 2000 us y periodo 20000 us, pero se mide ancho 3000 us y periodo 20000 us
servo_tb.vhd:55:7:@1800035ns:(report note): pos 8: ancho 3000 us, periodo 20000 us
servo_tb.vhd:50:7:@2400035ns:(assertion error): pos 1: se esperaba ancho 1125 us y periodo 20000 us, pero se mide ancho 2125 us y periodo 20000 us
servo_tb.vhd:55:7:@2400035ns:(report note): pos 1: ancho 2125 us, periodo 20000 us
servo_tb.vhd:50:7:@3000035ns:(assertion error): pos 7: se esperaba ancho 1875 us y periodo 20000 us, pero se mide ancho 2875 us y periodo 20000 us
servo_tb.vhd:55:7:@3000035ns:(report note): pos 7: ancho 2875 us, periodo 20000 us
servo_tb.vhd:50:7:@3600035ns:(assertion error): pos 15: se esperaba ancho 2000 us y periodo 20000 us, pero se mide ancho 3000 us y periodo 20000 us
servo_tb.vhd:55:7:@3600035ns:(report note): pos 15: ancho 3000 us, periodo 20000 us
servo_tb.vhd:71:5:@3600035ns:(report note): servo: todo OK
0
```

**Cómo se lee:** pon lo esperado y lo medido uno al lado del otro.

| pos | Esperado | Medido | Diferencia |
|-----|----------|--------|------------|
| 0 | 1000 | 2000 | +1000 |
| 1 | 1125 | 2125 | +1000 |
| 4 | 1500 | 2500 | +1000 |
| 7 | 1875 | 2875 | +1000 |
| 8 | 2000 | 3000 | +1000 |
| 15 | 2000 | 3000 | +1000 |

La diferencia es **la misma en todas las posiciones**: el error no depende de `pos`. En la fórmula
`base + pos × paso`, lo que no depende de `pos` es la **base**. El error es un **desplazamiento**, no una
pendiente. Así encontró David su error, sin abrir las ondas: el mensaje decía esperado y obtenido, y la
diferencia constante señalaba la base.

Y otra vez la trampa: seis `assertion error` y al final `servo: todo OK` con código 0. Por eso, para
**garantizar**, siempre `--assert-level=error`.

### 6 — Contrastar con un error de pendiente

Recupera el diseño y mete otro error, esta vez en el paso entre posiciones: `PASO_US` a 150 en vez de 125.

```bash
# Recupera servo.vhd tal como viene en el curso
git checkout -- servo.vhd
```

En `servo.vhd`, cambia la constante:

```vhdl
  constant PASO_US    : natural := 150;      -- antes: 125
```

Reanaliza y simula sin `--assert-level=error` para ver todas las posiciones:

```bash
ghdl -a --std=08 --workdir=build servo.vhd servo_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build servo_tb
```

```bash
ghdl -r --std=08 --workdir=build servo_tb
echo $?
```

**Resultado esperado:**

```text
servo_tb.vhd:55:7:@600035ns:(report note): pos 0: ancho 1000 us, periodo 20000 us
servo_tb.vhd:50:7:@1200035ns:(assertion error): pos 4: se esperaba ancho 1500 us y periodo 20000 us, pero se mide ancho 1600 us y periodo 20000 us
servo_tb.vhd:55:7:@1200035ns:(report note): pos 4: ancho 1600 us, periodo 20000 us
servo_tb.vhd:50:7:@1800035ns:(assertion error): pos 8: se esperaba ancho 2000 us y periodo 20000 us, pero se mide ancho 2200 us y periodo 20000 us
servo_tb.vhd:55:7:@1800035ns:(report note): pos 8: ancho 2200 us, periodo 20000 us
servo_tb.vhd:50:7:@2400035ns:(assertion error): pos 1: se esperaba ancho 1125 us y periodo 20000 us, pero se mide ancho 1150 us y periodo 20000 us
servo_tb.vhd:55:7:@2400035ns:(report note): pos 1: ancho 1150 us, periodo 20000 us
servo_tb.vhd:50:7:@3000035ns:(assertion error): pos 7: se esperaba ancho 1875 us y periodo 20000 us, pero se mide ancho 2050 us y periodo 20000 us
servo_tb.vhd:55:7:@3000035ns:(report note): pos 7: ancho 2050 us, periodo 20000 us
servo_tb.vhd:50:7:@3600035ns:(assertion error): pos 15: se esperaba ancho 2000 us y periodo 20000 us, pero se mide ancho 2200 us y periodo 20000 us
servo_tb.vhd:55:7:@3600035ns:(report note): pos 15: ancho 2200 us, periodo 20000 us
servo_tb.vhd:71:5:@3600035ns:(report note): servo: todo OK
0
```

**Cómo se lee:**

| pos | Esperado | Medido | Diferencia |
|-----|----------|--------|------------|
| 0 | 1000 | 1000 | 0 |
| 1 | 1125 | 1150 | +25 |
| 4 | 1500 | 1600 | +100 |
| 7 | 1875 | 2050 | +175 |
| 8 | 2000 | 2200 | +200 |

Ahora `pos 0` **pasa** y la diferencia **crece con `pos`**: +25 por cada posición, justo 150 − 125. El
error está en lo que multiplica a `pos`: es una **pendiente**. Con `--assert-level=error`, el primer fallo
sería `pos 4`; mirar solo ese no te habría dicho que `pos 0` está bien.

```bash
# Deja el diseño como estaba
git checkout -- servo.vhd
```

### 7 — Qué patrón de fallo apunta a qué error

Con los pasos 5 y 6 tienes dos filas de esta tabla. Las otras tres salen de simular otros cambios en el
mismo diseño (están en «Experimenta»):

| Patrón en los mensajes | Tipo de error | Dónde mirar en el servo |
|------------------------|---------------|-------------------------|
| Diferencia **constante** en todas las posiciones (+1000) | Desplazamiento | La base: `MIN_US` |
| Diferencia que **crece** con `pos`; `pos 0` bien | Pendiente | El paso: `PASO_US` |
| Diferencia de **+1** en todas | Error de uno (comparación `<=` en vez de `<`) | El [comparador](../glosario/03-combinacional.md#comparador) de `pwm` |
| Ancho bien, **periodo** mal en todas | El contador del periodo | `PERIODO_US` o su reinicio |
| Solo falla la posición **fuera de rango** (15) | El límite | La rama `else` de la saturación |

La regla: mira **cómo cambia** la diferencia entre esperado y medido al cambiar la entrada. Si no cambia,
el error no depende de esa entrada.

### 8 — Míralo en la placa

Pasa el testbench → míralo en la [placa virtual](../placa-virtual.md), con la vista de servo.

```bash
# Vuelve a la raíz y monta el servo en la placa (puerto 8080)
cd /workspaces/vhdl-diseno-digital-101
scripts/placa.sh ejercicios/M06-02-medir-tiempos
```

Ficha: [`scripts/placa.sh`](../comandos-lab.md#placa-sh)

**Resultado esperado** (última línea; Codespaces abre la página, o búscala en **PUERTOS** (PORTS) → 8080 → **Abrir en el navegador**):

```text
     0.00ns INFO     cocotb.servo                       Placa virtual de 'servo' en http://localhost:8080  (Ctrl+C para parar)
```

La placa genera el reloj de 10 ns y usa el mismo `CICLOS_US: 1` que el testbench (lo dice `placa.yaml`). En
**ENTRADAS**, pon `pos` a 0, después a 4 y después a 8: en **SALIDAS**, el brazo del servo va de un extremo
al centro y al otro extremo, y el ancho medido pasa de 10 000 ns a 15 000 ns y a 20 000 ns, con periodo de
200 000 ns. En el **Osciloscopio**, con la ventana de 1 000 000 ns, ves cinco pulsos por ventana y cómo se
ensanchan al subir `pos`. Para pararla, `Ctrl+C`, y vuelve a la carpeta:

```bash
# Vuelve a la carpeta del ejercicio
cd ejercicios/M06-02-medir-tiempos
```

## Comprueba tu entendimiento

**De nanosegundos a «µs» del diseño**
En Surfer, mide el pulso de la posición 8 (sube en 1 600 035 ns).
→ Baja en 1 620 035 ns: 20 000 ns de simulación = 2000 µs del diseño, como dice el `report` de `pos 8`.

**Qué dice una diferencia constante**
Con el error del paso 4, resta lo medido menos lo esperado en tres posiciones cualesquiera.
→ +1000 en todas: el error está en la base, no en el paso.

**Por qué dos `wait until rising_edge` seguidos**
Lee el comentario de cada uno en `probar`.
→ El primero deja acabar el periodo en curso; el segundo empieza un pulso entero con la nueva `pos`.

## Experimenta

**Predice** la salida de cada cambio antes de simular, y compruébalo. Simula sin `--assert-level=error` para
ver todas las posiciones, y recupera el diseño (`git checkout -- servo.vhd`) después de cada uno.

**1. Un error de uno en el comparador.** En la última línea de `servo.vhd`:

```vhdl
  pwm <= '1' when cuenta <= ancho else '0';   -- antes: cuenta < ancho
```

Reanaliza y simula todas las posiciones:

```bash
ghdl -a --std=08 --workdir=build servo.vhd servo_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build servo_tb
```

```bash
ghdl -r --std=08 --workdir=build servo_tb
```

**Resultado esperado** (las líneas de `assertion error`):

```text
servo_tb.vhd:50:7:@600035ns:(assertion error): pos 0: se esperaba ancho 1000 us y periodo 20000 us, pero se mide ancho 1001 us y periodo 20000 us
servo_tb.vhd:50:7:@1200035ns:(assertion error): pos 4: se esperaba ancho 1500 us y periodo 20000 us, pero se mide ancho 1501 us y periodo 20000 us
servo_tb.vhd:50:7:@1800035ns:(assertion error): pos 8: se esperaba ancho 2000 us y periodo 20000 us, pero se mide ancho 2001 us y periodo 20000 us
servo_tb.vhd:50:7:@2400035ns:(assertion error): pos 1: se esperaba ancho 1125 us y periodo 20000 us, pero se mide ancho 1126 us y periodo 20000 us
servo_tb.vhd:50:7:@3000035ns:(assertion error): pos 7: se esperaba ancho 1875 us y periodo 20000 us, pero se mide ancho 1876 us y periodo 20000 us
servo_tb.vhd:50:7:@3600035ns:(assertion error): pos 15: se esperaba ancho 2000 us y periodo 20000 us, pero se mide ancho 2001 us y periodo 20000 us
```

**Cómo se lee:** +1 constante. Es un desplazamiento, pero de un solo «µs»: la cuenta incluye un valor de
más (de 0 a `ancho`, ambos incluidos). Un servo real no lo notaría; un testbench que mide sí.

**2. Un periodo equivocado.** En las constantes de `servo.vhd`:

```vhdl
  constant PERIODO_US : natural := 25_000;   -- antes: 20_000
```

**Resultado esperado** (las líneas de `assertion error`, con los mismos comandos):

```text
servo_tb.vhd:50:7:@750035ns:(assertion error): pos 0: se esperaba ancho 1000 us y periodo 20000 us, pero se mide ancho 1000 us y periodo 25000 us
servo_tb.vhd:50:7:@1500035ns:(assertion error): pos 4: se esperaba ancho 1500 us y periodo 20000 us, pero se mide ancho 1500 us y periodo 25000 us
servo_tb.vhd:50:7:@2250035ns:(assertion error): pos 8: se esperaba ancho 2000 us y periodo 20000 us, pero se mide ancho 2000 us y periodo 25000 us
servo_tb.vhd:50:7:@3000035ns:(assertion error): pos 1: se esperaba ancho 1125 us y periodo 20000 us, pero se mide ancho 1125 us y periodo 25000 us
servo_tb.vhd:50:7:@3750035ns:(assertion error): pos 7: se esperaba ancho 1875 us y periodo 20000 us, pero se mide ancho 1875 us y periodo 25000 us
servo_tb.vhd:50:7:@4500035ns:(assertion error): pos 15: se esperaba ancho 2000 us y periodo 20000 us, pero se mide ancho 2000 us y periodo 25000 us
```

**Cómo se lee:** los anchos están **bien** y el periodo está mal en todas: el error no está en la fórmula del
ancho, sino en el contador del periodo. Hasta los instantes lo dicen: los `report` van de 750 000 ns en
750 000 ns (tres periodos de 250 000 ns), no de 600 000 en 600 000.

**3. Sin saturación.** En la asignación de `ancho`, cambia la rama `else` para que use `pos` aunque pase de 8:

```vhdl
  ancho <= MIN_US + to_integer(pos) * PASO_US when pos <= 8 else
           MIN_US + to_integer(pos) * PASO_US;   -- antes: MIN_US + 8 * PASO_US
```

**Resultado esperado** (las líneas de `assertion error`, con los mismos comandos):

```text
servo_tb.vhd:50:7:@3600035ns:(assertion error): pos 15: se esperaba ancho 2000 us y periodo 20000 us, pero se mide ancho 2875 us y periodo 20000 us
```

**Cómo se lee:** las cinco posiciones de 0 a 8 pasan; solo falla la que está **fuera de rango**. El error
está en el límite, y solo lo ve el testbench porque prueba un valor fuera de rango (`pos 15`). Un servo real
recibiría un pulso de 2875 µs e intentaría girar más allá de su tope.

## Reto

### 1 — Un testbench que vigile el periodo en todos los pulsos

**La situación:** un compañero dice que con medir un periodo por posición basta. Pero el periodo podría
cambiar justo cuando cambia `pos` (un pulso corto o largo en la transición), y `probar` se salta ese pulso a
propósito.

**Qué haces:** añade a `servo_tb.vhd` un segundo proceso, `vigilar_periodo`, que funcione en paralelo con
`estimulos`: después del reset, espera un flanco de subida de `pwm` y, en un bucle, mide el tiempo hasta el
siguiente flanco de subida y comprueba que son 20 000 «µs», contando cuántos periodos ha comprobado. Para que
no siga midiendo cuando se para el reloj, sal del bucle si `fin` es `true`.

**Pistas:** dentro de un proceso sin [lista de sensibilidad](../glosario/03-combinacional.md#lista-de-sensibilidad), `wait until rising_edge(pwm) or fin;` despierta
con el flanco o al acabar; `now` y `/ US` como en `probar`; `exit when fin;` sale del bucle. Usa
`severity error` y un mensaje con esperado y medido.

**Lo que buscas:** que el testbench siga pasando con el diseño correcto, y que el `report` del nuevo proceso
diga cuántos periodos ha comprobado.

<details>
<summary>Ver solución</summary>

Pega este proceso dentro de la `architecture`, después del proceso `estimulos` (antes de `end architecture sim;`):

```vhdl
  -- Vigila TODOS los periodos, también los de las transiciones de pos
  vigilar_periodo: process
    variable anterior : time;
    variable periodos : natural := 0;
  begin
    wait until rst = '0';
    wait until rising_edge(pwm);
    anterior := now;
    loop
      wait until rising_edge(pwm) or fin;
      exit when fin;
      assert (now - anterior) / US = 20_000
        report "periodo: se esperaban 20000 us, pero se miden " & to_string((now - anterior) / US) & " us"
        severity error;
      periodos := periodos + 1;
      anterior := now;
    end loop;
    report "vigilar_periodo: " & to_string(periodos) & " periodos OK";
    wait;
  end process vigilar_periodo;
```

Reanaliza, elabora y simula:

```bash
ghdl -a --std=08 --workdir=build servo.vhd servo_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build servo_tb
```

```bash
ghdl -r --std=08 --workdir=build servo_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

```text
servo_tb.vhd:55:7:@600035ns:(report note): pos 0: ancho 1000 us, periodo 20000 us
servo_tb.vhd:55:7:@1200035ns:(report note): pos 4: ancho 1500 us, periodo 20000 us
servo_tb.vhd:55:7:@1800035ns:(report note): pos 8: ancho 2000 us, periodo 20000 us
servo_tb.vhd:55:7:@2400035ns:(report note): pos 1: ancho 1125 us, periodo 20000 us
servo_tb.vhd:55:7:@3000035ns:(report note): pos 7: ancho 1875 us, periodo 20000 us
servo_tb.vhd:55:7:@3600035ns:(report note): pos 15: ancho 2000 us, periodo 20000 us
servo_tb.vhd:71:5:@3600035ns:(report note): servo: todo OK
servo_tb.vhd:93:5:@3600035ns:(report note): vigilar_periodo: 17 periodos OK
0
```

El nuevo proceso ha comprobado 17 periodos, todos de 20 000 µs. Los dos procesos van en paralelo: `estimulos` mueve `pos` y mide un pulso por posición; `vigilar_periodo`
comprueba cada periodo de la simulación, también los que siguen a un cambio de `pos`. Si un día el diseño
reiniciara el contador al cambiar la posición, este proceso lo cazaría aunque `probar` no lo viera.

**La regla:** una propiedad que debe cumplirse **siempre** (el periodo, un protocolo) se vigila con un proceso
propio durante toda la simulación, no solo en los instantes en que se mide otra cosa.

</details>

## Errores frecuentes

| Síntoma | Causa probable | Cómo arreglarlo |
|---------|----------------|-----------------|
| En Surfer el pulso mide 15 000 y el `report` dice 1500 | No es un error: Surfer muestra ns de simulación y el testbench divide entre `US = 10 ns` | 1 «µs» del diseño = 10 ns con `CICLOS_US = 1` |
| Solo ves el primer fallo y no sabes de qué tipo es | `--assert-level=error` para en el primero | Para diagnosticar, simula una vez sin la opción y compara todas las posiciones |
| Hay `assertion error` y aun así `servo: todo OK` y código 0 | Has simulado sin `--assert-level=error` | Para garantizar, simula siempre con la opción |
| La simulación no acaba nunca | El reloj no se para (`fin` no llega a `true`) o un `wait until` espera un flanco que nunca llega | Revisa que `estimulos` ponga `fin <= true` y que `pwm` tenga pulsos |
| `architecture "sim" of "servo_tb" is obsoleted by entity "servo"` | Has reanalizado solo `servo.vhd` | Reanaliza los dos: `ghdl -a … servo.vhd servo_tb.vhd` |
| La placa dice `port is already allocated` | Hay otra placa abierta en el 8080 | `Ctrl+C` en la terminal de la otra placa |

## Conclusiones

### Qué es medir tiempos en simulación

Un testbench mide tiempos como un osciloscopio con trigger: espera un flanco (`wait until rising_edge`),
mira la hora (`now`), espera el siguiente y resta. `time / time` da un entero en la unidad que elijas. Lo
que se mide se compara con la especificación en un `assert` cuyo mensaje dice **esperado y medido**.

```text
pwm  ___|‾‾‾‾‾‾‾‾|______________________|‾‾‾‾
        ^ subida := now
                 ^ ancho   = (now - subida) / US
                                        ^ periodo = (now - subida) / US
```

### Cómo debe ser

| Requisito | En el lab |
|-----------|-----------|
| Mide pulsos enteros, después de que el cambio haya hecho efecto | Dos `wait until rising_edge` antes de `subida := now` |
| Habla en las unidades de la especificación | `/ US`: 1500 µs, no 15 000 ns |
| Mensaje con esperado y medido | `se esperaba ancho 1000 … pero se mide ancho 2000` |
| Prueba extremos, centro, intermedios y fuera de rango | `pos` 0, 8, 4, 1, 7 y 15 |
| Escala el tiempo con un generic, sin tocar el diseño | `CICLOS_US => 1` |
| Garantiza con `--assert-level=error`; diagnostica viendo todos los fallos | Pasos 4 y 5 |

### Dónde se rompe y cómo lo has detectado

| Fallo | Cómo lo has visto | Qué provoca |
|-------|-------------------|-------------|
| Base 2000 en vez de `MIN_US` | +1000 en todas las posiciones | Desplazamiento: el servo nunca llega al extremo bajo |
| `PASO_US = 150` | La diferencia crece +25 por posición; `pos 0` bien | Pendiente: el recorrido se pasa |
| `cuenta <= ancho` | +1 en todas | Error de uno |
| `PERIODO_US = 25_000` | Anchos bien, periodo 25 000 en todas | El servo recibe 40 Hz en vez de 50 Hz |

### Cómo se perfecciona

- Interpreta el **patrón** de los fallos, no un fallo suelto: constante → base; crece con la entrada →
  pendiente; solo en un extremo → el límite.
- Vigila con un proceso aparte lo que debe cumplirse siempre (el periodo de todos los pulsos).
- Usa los cursores de Surfer para entender una medida concreta, y el testbench para comprobarlas todas.
- En proyectos grandes, bibliotecas como OSVVM o cocotb traen comprobadores de tiempos y de protocolos ya hechos.

### En una frase

> 🔑 Un testbench que mide con `now` y dice esperado y medido no solo detecta el error: su patrón te dice dónde está.
