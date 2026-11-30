# Lab — Cerradura con código

[← Página anterior](00-maquinas-de-estados.md) · [Siguiente página →](../M06-simulacion-y-validacion/README.md)

En este lab practicas la **[máquina de estados](../glosario/05-maquinas-de-estados.md#maquina-de-estados) de [Moore](../glosario/05-maquinas-de-estados.md#moore)** con una cerradura que se abre al teclear
1-2-3 (`ejercicios/M05-01-cerradura/`): lees su [testbench](../glosario/01-diseno-digital.md#testbench) como especificación, sigues el diagrama de
estados en el código, ves los estados por su nombre en las ondas, la rompes quitando una sola línea y
la abres en la [placa virtual](../glosario/01-diseno-digital.md#placa-virtual) con un teclado. Al final escribes tú un semáforo, una FSM que avanza con el
tiempo.

### Objetivo

Comprender qué es una FSM de Moore (estado, [transición](../glosario/05-maquinas-de-estados.md#transicion) y salida): cómo funciona, cómo debe ser, cómo se
detectan sus debilidades y cómo se mejora.

### Punto de partida

- Codespace del curso abierto, con la terminal en `/workspaces/vhdl-diseno-digital-101`.
- Ejercicio: `ejercicios/M05-01-cerradura/`, con el diseño `cerradura.vhd`, su testbench
  `cerradura_tb.vhd` y la descripción de la placa `placa.yaml`.
- El diseño dado **funciona**: su testbench pasa.

```bash
# Entra en la carpeta del ejercicio
cd ejercicios/M05-01-cerradura
```

Si has tocado los ficheros en otro momento y quieres volver al estado de partida:

```bash
# Desde la raíz del repositorio: deja la carpeta como viene en el curso
git checkout -- ejercicios/M05-01-cerradura
```

### Qué está pasando

El teclado de una puerta de garaje, de una alarma o de una caja fuerte no es un ordenador: suele ser un
circuito pequeño que **recuerda cuántas teclas correctas lleva** y decide con cada tecla nueva. Eso es
una máquina de estados: unos pocos [flip-flops](../glosario/04-secuencial.md#flip-flop-d) guardan el estado y una lógica combinacional decide el
siguiente.

| En la realidad | En este lab |
|----------------|-------------|
| El teclado de la puerta, con su circuito que detecta cada pulsación | La entrada `tecla` (4 bits, 0..F) y el pulso `tecla_valida`, de un ciclo, que dice «hay tecla nueva» |
| Lo que la cerradura recuerda | La señal `estado`, de un [tipo enumerado](../glosario/05-maquinas-de-estados.md#tipo-enumerado): `ESPERA`, `UNO`, `DOS`, `ABIERTO` |
| El relé que suelta el pestillo | La salida `abierta` (Moore: vale 1 solo en el estado `ABIERTO`) |
| El botón de cerrar | `rst`, el [reset síncrono](../glosario/04-secuencial.md#reset-sincrono), que vuelve a `ESPERA` |
| El oscilador de la placa | `clk`, un [reloj](../glosario/04-secuencial.md#reloj) de 10 ns |

El [diagrama de estados](../glosario/05-maquinas-de-estados.md#diagrama-de-estados) que describe el diseño (todas las flechas, solo en un flanco con
`tecla_valida = 1`; si no hay tecla, se queda donde está):

```mermaid
stateDiagram-v2
    [*] --> ESPERA : rst
    ESPERA --> UNO : tecla 1
    ESPERA --> ESPERA : otra tecla
    UNO --> DOS : tecla 2
    UNO --> ESPERA : otra tecla
    DOS --> ABIERTO : tecla 3
    DOS --> ESPERA : otra tecla
    ABIERTO --> ABIERTO : cualquier tecla
    note right of ABIERTO : abierta = 1
```

### 1 — Leer el testbench: qué tiene que hacer la cerradura

Antes del diseño, la especificación. Abre en el editor
[`cerradura_tb.vhd`](../../ejercicios/M05-01-cerradura/cerradura_tb.vhd). Tiene tres procedimientos
que hacen de «persona delante del teclado» y cinco casos:

```vhdl
    -- Pulsa una tecla: pone su valor y tecla_valida = 1 durante CICLOS_PULSO flancos, y luego la suelta
    procedure pulsar(k : natural) is
    begin
      tecla        <= std_logic_vector(to_unsigned(k, 4));
      tecla_valida <= '1';
      for i in 1 to CICLOS_PULSO loop
        wait until rising_edge(clk);
      end loop;
      wait for 1 ns;                           -- lejos del flanco, como hace la placa
      tecla_valida <= '0';
      wait until rising_edge(clk);
      wait for 1 ns;
    end procedure;
```

```vhdl
    --  secuencia            abierta
    reset;
    pulsar(1); pulsar(2); pulsar(3);
    comprobar("1-2-3",            '1');      -- el código abre

    pulsar(9);
    comprobar("1-2-3 y luego 9",  '1');      -- abierta sigue abierta, pulses lo que pulses

    reset;
    comprobar("reset",            '0');      -- el reset la cierra

    pulsar(1); pulsar(2); pulsar(4);
    comprobar("1-2-4",            '0');      -- una tecla mal: no abre

    pulsar(1); pulsar(1); pulsar(2); pulsar(3);
    comprobar("1-1-2-3",          '0');      -- en esta versión no abre (ver el reto)
```

| Pieza | Qué hace |
|-------|----------|
| `CICLOS_PULSO = 1` | Cada tecla dura **un** flanco de reloj: es el [pulso de un ciclo](../glosario/05-maquinas-de-estados.md#pulso-de-un-ciclo) que espera la FSM |
| `pulsar(k)` | Pone `tecla = k` y `tecla_valida = 1`, espera el flanco, baja `tecla_valida` y deja pasar otro ciclo |
| `reset` | `rst = 1` durante un flanco (el reset es síncrono) |
| `comprobar(caso, esperado)` | `assert` sobre `abierta`, con el mensaje «se esperaba … pero el circuito da …» |
| El caso `1-1-2-3` | Documenta una limitación: el segundo 1 hace volver a `ESPERA`. Es la especificación **de esta versión** |

### 2 — Leer el diseño con el diagrama al lado

Abre [`cerradura.vhd`](../../ejercicios/M05-01-cerradura/cerradura.vhd). Tiene los tres bloques de
cualquier FSM, y cada uno se corresponde con una parte del diagrama:

```vhdl
  type tipo_estado is (ESPERA, UNO, DOS, ABIERTO);
  signal estado, estado_sig : tipo_estado;             -- estado actual y el que toca en el próximo flanco
```

```vhdl
  -- 2) Lógica de siguiente estado (combinacional): process(all) = sensible a todo lo que lee
  siguiente: process (all)
  begin
    estado_sig <= estado;                             -- por defecto: quedarse (evita latches)
    if tecla_valida = '1' then
      case estado is
        when ESPERA  => if tecla = x"1" then estado_sig <= UNO;     else estado_sig <= ESPERA; end if;
        when UNO     => if tecla = x"2" then estado_sig <= DOS;     else estado_sig <= ESPERA; end if;
        when DOS     => if tecla = x"3" then estado_sig <= ABIERTO; else estado_sig <= ESPERA; end if;
        when ABIERTO => null;                         -- abierta hasta el reset
      end case;
    end if;
  end process siguiente;

  -- 3) Salida de Moore: depende solo del estado
  abierta <= '1' when estado = ABIERTO else '0';
```

| En el diagrama | En el código |
|----------------|--------------|
| Los cuatro círculos | `type tipo_estado is (ESPERA, UNO, DOS, ABIERTO)` |
| `[*] --> ESPERA : rst` | El proceso `registro`: `if rst = '1' then estado <= ESPERA` |
| Cada flecha con su condición | Un `when` del `case` y su `if tecla = …` |
| «Si no hay tecla, se queda» (las flechas que no se dibujan) | `estado_sig <= estado;` antes del `if` |
| `abierta = 1` dentro de `ABIERTO` | `abierta <= '1' when estado = ABIERTO else '0'` |

El proceso `registro` (arriba en el fichero) es el único con reloj: en cada flanco copia `estado_sig` en
`estado`. Todo lo demás es combinacional.

### 3 — Simular con los comandos explícitos

Analiza el diseño y el testbench (primero el diseño, que el testbench usa), elabora el testbench y
simúlalo grabando las ondas.

GHDL no crea la carpeta de trabajo:

```bash
mkdir -p build
```

Analiza de abajo arriba: primero el diseño, después el testbench.

```bash
ghdl -a --std=08 --workdir=build cerradura.vhd cerradura_tb.vhd
```

Elabora el testbench: se le pasa la ENTIDAD.

```bash
ghdl -e --std=08 --workdir=build cerradura_tb
```

Simula: para con error si un assert falla y graba las ondas.

```bash
ghdl -r --std=08 --workdir=build cerradura_tb --assert-level=error --wave=build/wave.ghw
echo $?   # Código de salida: 0 = todo bien
```

Fichas: [`ghdl -a`](../comandos-lab.md#ghdl-a) · [`ghdl -e`](../comandos-lab.md#ghdl-e) · [`ghdl -r`](../comandos-lab.md#ghdl-r).

**Resultado esperado:**

```text
cerradura_tb.vhd:77:5:@246ns:(report note): cerradura: 5 casos OK
simulation finished @246ns
0
```

Los cinco casos pasan en 246 ns simulados (unos 24 ciclos de reloj) y el [código de salida](../glosario/06-simulacion.md#assert-level) es 0.

> [!TIP]
> Cuando ya sabes qué hace cada comando, el atajo del curso los encadena (desde la raíz del repositorio):
>
> ```bash
> # Lo mismo que los cuatro comandos de arriba (ficha: ../comandos-lab.md#sim-sh)
> scripts/sim.sh ejercicios/M05-01-cerradura
> ```
>
> Ficha: [`scripts/sim.sh`](../comandos-lab.md#sim-sh).

### 4 — Ver los estados por su nombre en Surfer

Las ondas enseñan lo que el `assert` solo resume: **cuándo** cambia cada estado. Abre `build/wave.ghw`
con [Surfer](../glosario/01-diseno-digital.md#surfer) ([cómo abrirlo](../surfer.md#abrir)).

```bash
# Abre las ondas en Surfer (o haz clic en build/wave.ghw en el Explorador)
code build/wave.ghw
```

1. En **Scopes**, haz clic en `cerradura_tb` y, en **Variables**, añade `clk`, `rst`, `tecla_valida`,
   `tecla` y `abierta` ([añadir señales](../surfer.md#anadir-senales)). Pon `tecla` en **Format** →
   **Unsigned** ([ver un bus como número](../surfer.md#formato-bus)).
2. En **Scopes**, despliega `cerradura_tb` y haz clic en `dut`. Añade `estado` y `estado_sig`: son señales
   internas del diseño, no patillas, y solo se ven dentro de `dut`.
3. Pon el cursor ([cursor](../surfer.md#cursores)) en estos instantes:

| Instante | Qué ves | Por qué |
|----------|---------|---------|
| 6 ns | `tecla = 1`, `tecla_valida = 1`; `estado_sig` pasa a `uno`; `estado` sigue en `espera` | La lógica combinacional ya ha decidido, pero el estado solo cambia en el flanco |
| 15 ns | Flanco: `estado` pasa a `uno` | El [registro](../glosario/04-secuencial.md#registro) copia `estado_sig` en `estado` |
| 15–16 ns | `estado_sig` vale `espera` durante 1 ns | Con `estado = UNO` y la tecla 1 aún pulsada, la flecha «otra tecla» apunta a `ESPERA`. No importa: a 16 ns baja `tecla_valida` y el próximo flanco (25 ns) ya ve `uno` |
| 35 ns | `estado` pasa a `dos` | Tecla 2 |
| 55 ns | `estado` pasa a `abierto` y `abierta` sube a 1 | Moore: la salida cambia con el estado, en el flanco |
| 95 ns | `estado` vuelve a `espera` y `abierta` baja | El `reset` del tercer caso |

Surfer escribe dentro de la banda de `estado` el **nombre** del estado y no un número: el fichero GHW
guarda el tipo enumerado con sus nombres (en minúsculas, como los guarda [GHDL](../glosario/01-diseno-digital.md#ghdl)).

![Ondas de la cerradura con el cursor en 27 ns: estado_sig ya vale dos y estado sigue en uno hasta el flanco de 35 ns](../img/M05-01-estados.png)

> [!NOTE]
> Estos instantes salen del testbench: el reset ocupa el flanco de 5 ns y cada `pulsar` sube la tecla
> 1 ns después de un flanco. Si añades una señal y ves «Not available», es de una vista anterior: quítala.

### 5 — Romper: quitar el valor por defecto

En el proceso `siguiente`, la línea `estado_sig <= estado;` parece de adorno: el `case` ya asigna
`estado_sig` en casi todas las ramas. Comprueba qué pasa sin ella. En `cerradura.vhd`, comenta la línea 37:

```vhdl
    -- estado_sig <= estado;                          -- por defecto: quedarse (evita latches)
```

Reanaliza los dos ficheros (si solo analizas el diseño, el testbench queda obsoleto):

```bash
ghdl -a --std=08 --workdir=build cerradura.vhd cerradura_tb.vhd
```

Elabora `cerradura_tb`:

```bash
ghdl -e --std=08 --workdir=build cerradura_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build cerradura_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
cerradura_tb.vhd:53:7:@66ns:(assertion error): 1-2-3: se esperaba abierta=1, pero el circuito da abierta=0
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

Compila sin errores, pero el código correcto ya no abre. Vuelve a abrir `build/wave.ghw` en Surfer
con `estado` y `estado_sig`:

| Instante | Con el [valor por defecto](../glosario/03-combinacional.md#valor-por-defecto) | Sin él |
|----------|--------------------------|--------|
| 15 ns | `estado` → `uno`; `estado_sig` → `espera` (tecla aún pulsada) | Igual |
| 16 ns | `tecla_valida` baja → `estado_sig` vuelve a `uno` | `tecla_valida` baja → **nadie asigna** `estado_sig`: se queda en `espera` |
| 25 ns | `estado` sigue en `uno` | `estado` vuelve a `espera`: se ha olvidado del 1 |

Cuando `tecla_valida = 0`, ninguna rama asigna `estado_sig`, así que la señal **conserva** su valor
anterior: el proceso ya no es combinacional, se ha convertido en una memoria sin reloj, un **[latch](../glosario/03-combinacional.md#latch)**.

### 6 — Confirmarlo con la síntesis

La simulación enseña el síntoma; la [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) dice el nombre. Pide a GHDL el circuito de la cerradura
rota ([ficha de `ghdl --synth`](../comandos-lab.md#ghdl-synth)):

```bash
# Sintetiza el diseño (no el testbench) a Verilog
ghdl --synth --std=08 --workdir=build --out=verilog cerradura > build/cerradura.v
echo $?
```

**Resultado esperado:**

```text
cerradura.vhd:35:3:error: latch infered for net "estado_sig" (use --latches)
  siguiente: process (all)
  ^
1
```

GHDL se niega a sintetizarlo: en el proceso de la línea 35 ha encontrado un latch en `estado_sig`. Un
latch en una FSM casi siempre es un error, y por eso la síntesis no lo acepta salvo que se le pida con
`--latches`. El arreglo no es ese: es volver a poner el valor por defecto.

### 7 — Volver al diseño correcto

Deshaz el cambio y comprueba que todo vuelve a pasar. **El testbench es la especificación**: se arregla
el diseño, no el test.

Recupera `cerradura.vhd` tal como viene en el curso:

```bash
git checkout -- cerradura.vhd
```

Reanaliza, elabora y simula:

```bash
ghdl -a --std=08 --workdir=build cerradura.vhd cerradura_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build cerradura_tb
```

```bash
ghdl -r --std=08 --workdir=build cerradura_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
cerradura_tb.vhd:77:5:@246ns:(report note): cerradura: 5 casos OK
simulation finished @246ns
0
```

### 8 — Abrirla en la placa virtual

Pasa el testbench → míralo en la placa. Abre [`placa.yaml`](../../ejercicios/M05-01-cerradura/placa.yaml):

```yaml
top: cerradura           # entidad que se "monta" en la placa (el diseño, no el testbench)

reloj: { senal: clk, periodo_ns: 10 }   # la placa genera el reloj de 10 ns
ns_por_paso: 10          # un paso de la placa = un ciclo de reloj: el pulso de la tecla dura un ciclo

entradas:
  - { senal: rst, control: pulsador }   # vale 1 mientras lo mantienes pulsado
  - senal: tecla
    ancho: 4
    control: teclado     # teclado hexadecimal 4x4
    pulso: tecla_valida  # al pulsar una tecla, tecla_valida = 1 durante un paso (tecla y pulso a la vez)

salidas:
  - { senal: abierta }   # LED: 1 = abierta
```

El teclado de la placa hace lo mismo que `pulsar` del testbench: al pulsar una tecla envía **a la vez**
el valor en `tecla` y `tecla_valida = 1`, y en el paso siguiente `tecla_valida = 0`. Como un paso son
10 ns, el pulso dura exactamente un ciclo de reloj.

```bash
# Vuelve a la raíz del repositorio y arranca la placa (ficha: ../comandos-lab.md#placa-sh)
cd ../..
scripts/placa.sh ejercicios/M05-01-cerradura
```

**Resultado esperado** (última línea; antes salen los mensajes de carga de cocotb):

```text
     0.00ns INFO     cocotb.cerradura                   Placa virtual de 'cerradura' en http://localhost:8080  (Ctrl+C para parar)
```

Abre la página (pestaña **PUERTOS** (PORTS) → puerto 8080, «Placa virtual» → **Abrir en el navegador**; ver
[la placa virtual](../placa-virtual.md#arrancar)) y:

1. En **ENTRADAS**, en el teclado de `tecla`, pulsa **1**, **2** y **3**, una tras otra.
2. En **SALIDAS**, el LED de `abierta` se enciende al pulsar el **3**, y sigue encendido aunque pulses
   otras teclas.
3. Mantén pulsado **rst** un momento: el LED se apaga. La cerradura vuelve a `ESPERA`.
4. Prueba **1**, **2**, **4**: el LED no se enciende.

En el **Osciloscopio** ves cada pulso de `tecla_valida` como una aguja de 10 ns y `abierta` subiendo en
el flanco siguiente al pulso del 3. Para terminar, `Ctrl+C` en la terminal.

> [!IMPORTANT]
> **La placa enseña; el testbench con `assert` garantiza.** En la placa has probado las secuencias que
> se te han ocurrido; el testbench prueba las cinco de la especificación cada vez que simulas.

## Comprueba tu entendimiento

**El estado decide la salida**
En Surfer, con `estado` y `abierta` en la vista, pon el cursor en cualquier instante entre 55 y 95 ns.
→ `estado = abierto` y `abierta = 1`; fuera de ese tramo, `abierta = 0`. Es una salida de Moore: mirando
solo el estado sabes cuánto vale.

**`estado_sig` adelanta, `estado` obedece al reloj**
En Surfer, compara `estado_sig` y `estado` alrededor de 26 ns.
→ `estado_sig` cambia a `dos` a 26 ns (en cuanto llega la tecla 2) y `estado` no lo hace hasta el flanco
de 35 ns.

**El valor por defecto no es de adorno**
Comenta `estado_sig <= estado;` y simula.
→ `1-2-3: se esperaba abierta=1, pero el circuito da abierta=0`; y `ghdl --synth` responde
`latch infered for net "estado_sig"`. Al recuperar la línea, `cerradura: 5 casos OK`.

## Investiga

**¿Qué [codificación](../glosario/05-maquinas-de-estados.md#codificacion-de-estados) ha elegido la síntesis para los estados?** El VHDL dice `ESPERA`, `UNO`, `DOS`,
`ABIERTO`; los flip-flops guardan bits. Pide el circuito de la cerradura correcta y busca las
comparaciones con `estado`.

En `ejercicios/M05-01-cerradura`, con `cerradura.vhd` sin tocar:

```bash
mkdir -p build
```

En `ejercicios/M05-01-cerradura`, analiza `cerradura.vhd`:

```bash
ghdl -a --std=08 --workdir=build cerradura.vhd
```

Sintetiza `cerradura` a Verilog:

```bash
ghdl --synth --std=08 --workdir=build --out=verilog cerradura > build/cerradura.v
```

Cada comparación del estado con un valor concreto, con la línea del VHDL de la que sale:

```bash
grep -B1 "estado ==" build/cerradura.v
```

**Resultado esperado:**

```text
  /* cerradura.vhd:40:9  */
  assign n14_o = estado == 2'b00;
--
  /* cerradura.vhd:41:9  */
  assign n21_o = estado == 2'b01;
--
  /* cerradura.vhd:42:9  */
  assign n28_o = estado == 2'b10;
  /* cerradura.vhd:43:9  */
  assign n30_o = estado == 2'b11;
--
  /* cerradura.vhd:49:30  */
  assign n38_o = estado == 2'b11;
```

| Línea del VHDL | Qué es | Código |
|----------------|--------|--------|
| 40 | `when ESPERA` | `00` |
| 41 | `when UNO` | `01` |
| 42 | `when DOS` | `10` |
| 43 | `when ABIERTO` | `11` |
| 49 | `abierta <= '1' when estado = ABIERTO` | `11` |

Codificación **binaria**, en el orden en que escribiste los estados: 4 estados en 2 flip-flops. Si
quieres verlo dibujado, el esquema ([ficha](../comandos-lab.md#ghdl-synth)) tiene un único registro de
2 bits (`$sdffe`, un flip-flop con reset síncrono y [enable](../glosario/04-secuencial.md#enable)) y un `$pmux`, el `case`:

```bash
# Dibuja el circuito: deja build/cerradura.svg
yosys -q -p "read_verilog build/cerradura.v; proc; opt; clean -purge; show -format svg -prefix build/cerradura cerradura"
```

## Experimenta

**¿Y si la tecla dura dos ciclos?** En la placa, una tecla dura un paso porque un paso es un ciclo. En
el testbench lo decide `CICLOS_PULSO`. **Predice** antes de cambiarlo: con la tecla 1 pulsada durante
dos flancos, ¿en qué estado se queda la cerradura? (Mira el diagrama: estando en `UNO`, ¿a dónde lleva
un 1?)

En `cerradura_tb.vhd`, cambia `CICLOS_PULSO : positive := 1;` por `2` y simula.

Reanaliza el testbench cambiado, elabora y simula:

```bash
ghdl -a --std=08 --workdir=build cerradura.vhd cerradura_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build cerradura_tb
```

```bash
ghdl -r --std=08 --workdir=build cerradura_tb --assert-level=error --wave=build/wave.ghw
```

**Resultado esperado:**

```text
cerradura_tb.vhd:53:7:@96ns:(assertion error): 1-2-3: se esperaba abierta=1, pero el circuito da abierta=0
ghdl:error: assertion failed
ghdl:error: simulation failed
```

La FSM **avanza de más**: con el 1 pulsado dos flancos, va `ESPERA` → `UNO` (primer flanco) → `ESPERA`
(segundo flanco: en `UNO`, un 1 es «otra tecla»). Con el 2 y el 3 ya está en `ESPERA`, que solo avanza
con un 1. En Surfer, `estado` está en `uno` solo de 15 a 25 ns y ya no vuelve a moverse.

Lo mismo pasaría en la placa si un paso fuera más largo que un ciclo: con `ns_por_paso: 20` en
`placa.yaml`, cada pulso de `tecla_valida` dura 20 ns, dos flancos, y 1-2-3 no enciende `abierta`. Por
eso la placa del lab usa `ns_por_paso: 10` (un paso = un periodo) y envía tecla y pulso de un paso a la
vez: **una tecla tiene que durar un ciclo o la FSM la cuenta varias veces**.

Vuelve a dejar `CICLOS_PULSO : positive := 1;`.

## Constrúyelo tú: tu propio semáforo

**Qué está pasando:** la cerradura venía hecha y avanzaba con teclas. Ahora escribes tú, bloque a
bloque, una FSM de Moore que avanza **con el tiempo**: un semáforo que está `T_VERDE` ciclos en verde,
`T_AMBAR` en ámbar y `T_ROJO` en rojo, y vuelve a empezar. No hay otro reloj: un [contador](../glosario/04-secuencial.md#contador) cuenta cuántos
ciclos lleva en el estado actual, y la transición salta cuando llega a la duración. Las duraciones son
**[generics](../glosario/04-secuencial.md#generic)**: con el mismo VHDL, el testbench usa pocos ciclos (5, 2 y 4) y la placa, muchos, para verlo
a ritmo humano. Su testbench, `semaforo_tb.vhd`, es la especificación: comprueba la secuencia
verde → ámbar → rojo → verde y cuántos ciclos dura cada luz.

**Cómo se trabaja en cada paso:**

1. Lees para qué es el paso y qué hace el bloque.
2. Copias el bloque y lo pegas en el fichero, **debajo del comentario de ese paso** (`-- --- PASO N …`), en lugar de la línea `-- (pega aquí el bloque del paso N)`.
3. Guardas y vuelves a simular con los mismos comandos. La salida cambia paso a paso: cada vez fallan menos casos.

### 1 — Abrir el esqueleto y simularlo tal cual

**Para qué:** ver la especificación funcionando contra un semáforo vacío, antes de escribir nada.

**Qué ocurre:** abres [`construye/M05-01-cerradura/semaforo.vhd`](../../construye/M05-01-cerradura/semaforo.vhd).
Tiene la `entity` completa, con los generics `T_VERDE`, `T_AMBAR`, `T_ROJO` y las salidas `luz_verde`,
`luz_ambar`, `luz_roja`, y una `architecture` con cuatro huecos. Abre también
[`semaforo_tb.vhd`](../../construye/M05-01-cerradura/semaforo_tb.vhd): el procedimiento `fase` cuenta los
ciclos que las luces se quedan en una combinación y lo compara con lo esperado. Simulas sin tocar nada.

Desde la raíz del repositorio:

```bash
cd construye/M05-01-cerradura
mkdir -p build
```

Analiza `semaforo.vhd` y `semaforo_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build semaforo.vhd semaforo_tb.vhd
```

Elabora `semaforo_tb`:

```bash
ghdl -e --std=08 --workdir=build semaforo_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build semaforo_tb --assert-level=error --wave=build/wave.ghw
```

**Resultado esperado:**

```text
semaforo_tb.vhd:53:9:@6ns:(assertion error): verde: se esperaban 5 ciclos con verde=1 ambar=0 rojo=0, pero el circuito da 0 ciclos (verde=U ambar=U rojo=U)
ghdl:error: assertion failed
ghdl:error: simulation failed
```

**Cómo se lee:** el esqueleto compila y simula, pero nadie escribe las luces: valen `U`. La primera fase
ya falla con el mensaje de esperado y obtenido: se esperaban 5 ciclos en verde y hay 0.

### 2 — El tipo enumerado y las señales

**Para qué:** dar nombre a los estados y declarar lo que el semáforo recuerda: en qué luz está y
cuántos ciclos lleva en ella.

**Qué ocurre:** este bloque va en la zona de declaraciones, entre `architecture … is` y `begin`.

Pega debajo de `-- --- PASO 2`:

```vhdl
  type tipo_estado is (VERDE, AMBAR, ROJO);         -- un nombre por estado
  signal estado, estado_sig : tipo_estado;          -- estado actual y el del próximo flanco
  signal cuenta : natural range 0 to 1023 := 0;     -- ciclos que lleva en el estado actual
```

**Resultado esperado** (igual que antes):

```text
semaforo_tb.vhd:53:9:@6ns:(assertion error): verde: se esperaban 5 ciclos con verde=1 ambar=0 rojo=0, pero el circuito da 0 ciclos (verde=U ambar=U rojo=U)
ghdl:error: assertion failed
ghdl:error: simulation failed
```

**Cómo se lee:** las declaraciones no hacen nada por sí solas: todavía no hay hardware que las use. Los
estados se llaman `VERDE`, `AMBAR`, `ROJO` y las salidas `luz_verde`, `luz_ambar`, `luz_roja` porque VHDL
no distingue mayúsculas: un estado `VERDE` y un puerto `verde` serían el mismo nombre. `range 0 to 1023`
dice cuántos bits necesita el contador (10).

### 3 — El registro de estado y el contador de tiempo

**Para qué:** construir la memoria de la FSM: en cada flanco, el estado pasa a ser el siguiente, y el
contador cuenta los ciclos que lleva en él.

**Qué ocurre:** pegas el proceso con reloj, debajo de `begin`.

Pega debajo de `-- --- PASO 3`:

```vhdl
  registro: process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        estado <= VERDE;
        cuenta <= 0;
      else
        estado <= estado_sig;
        if estado_sig /= estado then
          cuenta <= 0;                              -- cambia de estado: el tiempo empieza de cero
        else
          cuenta <= cuenta + 1;                     -- sigue en el estado: un ciclo más
        end if;
      end if;
    end if;
  end process registro;
```

**Resultado esperado** (igual que antes):

```text
semaforo_tb.vhd:53:9:@6ns:(assertion error): verde: se esperaban 5 ciclos con verde=1 ambar=0 rojo=0, pero el circuito da 0 ciclos (verde=U ambar=U rojo=U)
ghdl:error: assertion failed
ghdl:error: simulation failed
```

**Cómo se lee:** ya hay flip-flops para `estado` y `cuenta`, pero las luces siguen sin escribirse. El
contador vuelve a 0 justo en el flanco en que cambia el estado, así que `cuenta` dice cuántos ciclos
lleva el semáforo en la luz actual: el tiempo se fabrica contando, con el mismo reloj.

### 4 — Las salidas de Moore

**Para qué:** encender cada luz según el estado, y solo según el estado.

**Qué ocurre:** pegas tres [asignaciones concurrentes](../glosario/02-lenguaje-vhdl.md#asignacion-concurrente), una por luz.

Pega debajo de `-- --- PASO 4`:

```vhdl
  luz_verde <= '1' when estado = VERDE else '0';
  luz_ambar <= '1' when estado = AMBAR else '0';
  luz_roja  <= '1' when estado = ROJO  else '0';
```

**Resultado esperado:**

```text
semaforo_tb.vhd:49:9:@66ns:(report error): verde: se esperaban 5 ciclos, pero el circuito sigue en verde despues de 6 ciclos (verde=1 ambar=0 rojo=0)
ghdl:error: report failed
ghdl:error: simulation failed
```

**Cómo se lee:** ahora hay luces, pero el semáforo se queda en verde para siempre: nadie asigna
`estado_sig`, que vale `VERDE` (el primer valor del tipo), y el registro copia `VERDE` en cada flanco. El
testbench lo detecta: la fase verde pasa de los 5 ciclos y sigue (el mensaje sale como `report error` porque es un `report … severity error`, no un `assert`).

### 5 — La lógica de siguiente estado

**Para qué:** escribir el diagrama: cada luz pasa a la siguiente cuando el contador llega a su duración.

**Qué ocurre:** pegas el [proceso combinacional](../glosario/03-combinacional.md#proceso-combinacional), con el valor por defecto primero.

Pega debajo de `-- --- PASO 5`:

```vhdl
  siguiente: process (all)
  begin
    estado_sig <= estado;                           -- por defecto: quedarse (evita latches)
    case estado is
      when VERDE => if cuenta = T_VERDE - 1 then estado_sig <= AMBAR; end if;
      when AMBAR => if cuenta = T_AMBAR - 1 then estado_sig <= ROJO;  end if;
      when ROJO  => if cuenta = T_ROJO  - 1 then estado_sig <= VERDE; end if;
    end case;
  end process siguiente;
```

**Resultado esperado:**

```text
semaforo_tb.vhd:58:9:@56ns:(report note): verde: 5 ciclos, de 6 ns a 56 ns
semaforo_tb.vhd:58:9:@76ns:(report note): ambar: 2 ciclos, de 56 ns a 76 ns
semaforo_tb.vhd:58:9:@116ns:(report note): rojo: 4 ciclos, de 76 ns a 116 ns
semaforo_tb.vhd:58:9:@166ns:(report note): verde: 5 ciclos, de 116 ns a 166 ns
semaforo_tb.vhd:74:5:@176ns:(report note): semaforo: 4 fases OK
simulation finished @176ns
```

**Cómo se lee:** las cuatro fases pasan, cada una con su duración y su intervalo. La comparación es con
`T - 1` porque `cuenta` empieza en 0: en verde cuenta 0, 1, 2, 3, 4 (cinco ciclos) y en el flanco en que
vale 4, `estado_sig` ya es `AMBAR`. Es el mismo modelo de [dos procesos](../glosario/05-maquinas-de-estados.md#modelo-de-dos-procesos) que la cerradura; lo que hace
avanzar la máquina es el contador, no una tecla.

```mermaid
stateDiagram-v2
    [*] --> VERDE : rst
    VERDE --> AMBAR : cuenta = T_VERDE - 1
    AMBAR --> ROJO : cuenta = T_AMBAR - 1
    ROJO --> VERDE : cuenta = T_ROJO - 1
```

### 6 — Verlo en la placa, a ritmo humano

**Para qué:** ver tu semáforo funcionando, con duraciones que se puedan seguir a ojo, sin cambiar el VHDL.

**Qué ocurre:** abres [`construye/M05-01-cerradura/placa.yaml`](../../construye/M05-01-cerradura/placa.yaml)
y arrancas la placa desde la raíz del repositorio.

```yaml
top: semaforo
genericos: { T_VERDE: 90, T_AMBAR: 30, T_ROJO: 90 }   # a 30 ciclos por segundo: 3 s, 1 s y 3 s
reloj: { senal: clk, periodo_ns: 10 }   # la placa genera el reloj de 10 ns
ns_por_paso: 10          # un paso = un ciclo de reloj
pasos_por_segundo: 30    # 30 ciclos por segundo real
```

```bash
# Desde la raíz del repositorio (Ctrl+C para parar)
cd ../..
scripts/placa.sh construye/M05-01-cerradura
```

**Resultado esperado:** en **SALIDAS**, `luz_verde` encendida unos 3 s, `luz_ambar` 1 s y `luz_roja` 3 s,
una sola luz a la vez, y vuelta a empezar. En el **Osciloscopio**, verde dura 900 ns simulados (90
ciclos), ámbar 300 ns y rojo 900 ns. Si mantienes **rst**, se queda en verde.

**Cómo se lee:** `genericos` pasa `-gT_VERDE=90 …` al diseño: el mismo `semaforo.vhd` que en el
testbench dura 5, 2 y 4 ciclos, aquí dura 90, 30 y 90. En un semáforo de verdad, con un reloj de 50 MHz,
serían decenas de millones de ciclos: solo cambian los generics.

### 7 — Decide tú: cambia la duración del ámbar

**Para qué:** comprobar que la duración es solo un parámetro, y predecir cómo se mueve toda la secuencia.

**Qué ocurre:** el testbench también tiene los generics `T_VERDE`, `T_AMBAR`, `T_ROJO` y se los pasa al
semáforo, así que puedes cambiarlos desde la línea de comandos, sin editar nada. **Predice** antes de
ejecutar: con `T_AMBAR = 3`, ¿cuántos ciclos dura el ámbar, en qué instante empieza el rojo y pasa el
testbench?

```bash
# En construye/M05-01-cerradura: la misma simulación con el ámbar de 3 ciclos
ghdl -r --std=08 --workdir=build semaforo_tb -gT_AMBAR=3 --assert-level=error
```

**Resultado esperado** (líneas que cambian):

```text
semaforo_tb.vhd:58:9:@56ns:(report note): verde: 5 ciclos, de 6 ns a 56 ns
semaforo_tb.vhd:58:9:@86ns:(report note): ambar: 3 ciclos, de 56 ns a 86 ns
semaforo_tb.vhd:58:9:@126ns:(report note): rojo: 4 ciclos, de 86 ns a 126 ns
semaforo_tb.vhd:58:9:@176ns:(report note): verde: 5 ciclos, de 126 ns a 176 ns
semaforo_tb.vhd:74:5:@186ns:(report note): semaforo: 4 fases OK
simulation finished @186ns
```

**Cómo se lee:** el ámbar dura 3 ciclos, de 56 a 86 ns; el rojo y el segundo verde se retrasan 10 ns (un
ciclo) y todo sigue pasando, porque la especificación y el diseño leen el mismo generic. No ha hecho
falta volver a analizar ni elaborar: los generics se fijan al simular.

## Reto

### 1 — Que 1-1-2-3 también abra

**La situación:** alguien teclea el código con prisa y le sale 1-1-2-3. La cerradura del lab no abre:
el segundo 1 la devuelve a `ESPERA`, y el 2 y el 3 ya no sirven. Un compañero propone que, si estando en
`UNO` llega otro 1, la cerradura **se quede en `UNO`**: ese último 1 puede ser el principio del código.

**Qué haces:** primero cambias la **especificación**, después el diseño.

1. En `ejercicios/M05-01-cerradura/cerradura_tb.vhd`, el último caso pasa a esperar que abra:

   ```vhdl
       comprobar("1-1-2-3",          '1');      -- especificación nueva: el último 1 empieza el código
   ```

2. Simula: el testbench nuevo tiene que **fallar** con el diseño de siempre.
3. En `cerradura.vhd`, cambia la rama `when UNO` del proceso `siguiente` y vuelve a simular.

**Pistas:** dentro de un `when` cabe un `if … elsif … else … end if;`. Mira el diagrama: solo cambia una
flecha, la de `UNO` con la tecla 1.

**Lo que buscas:** con el testbench nuevo, primero
`1-1-2-3: se esperaba abierta=1, pero el circuito da abierta=0` y, después de cambiar el diseño,
`cerradura: 5 casos OK`.

<details>
<summary>Ver solución</summary>

Con el testbench nuevo y el diseño de siempre:

```text
cerradura_tb.vhd:53:7:@236ns:(assertion error): 1-1-2-3: se esperaba abierta=1, pero el circuito da abierta=0
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

La rama `when UNO` del proceso `siguiente`:

```vhdl
        when UNO     => if    tecla = x"2" then estado_sig <= DOS;
                        elsif tecla = x"1" then estado_sig <= UNO;     -- otro 1: puede ser el principio
                        else                    estado_sig <= ESPERA;
                        end if;
```

```text
cerradura_tb.vhd:77:5:@246ns:(report note): cerradura: 5 casos OK
simulation finished @246ns
0
```

En el diagrama, la flecha `UNO --> ESPERA` con el 1 pasa a ser `UNO --> UNO`. No hace falta ningún
estado nuevo: el estado `UNO` ya significa «la última tecla ha sido un 1». Ojo, el arreglo no es
completo: con 1-2-1-2-3 la cerradura sigue sin abrir (en `DOS`, un 1 la manda a `ESPERA` en vez de a
`UNO`); si añades ese caso al testbench, falla con
`1-2-1-2-3: se esperaba abierta=1, pero el circuito da abierta=0`. En una cerradura real, cada estado
tiene que saber a dónde ir con **cada** tecla que puede llegar.

**La regla:** un comportamiento nuevo se escribe **primero en el testbench** (que falla) y después en el
diseño (que lo hace pasar). En una FSM, cambiar el comportamiento es cambiar flechas del diagrama, y cada
flecha es una rama del `case`.

</details>

## Errores frecuentes

| Síntoma | Causa probable | Cómo arreglarlo |
|---------|----------------|-----------------|
| `1-2-3: se esperaba abierta=1, pero el circuito da abierta=0` y `ghdl --synth` dice `latch infered for net "estado_sig"` | Falta el valor por defecto `estado_sig <= estado;` en el proceso combinacional | Ponlo como primera línea del proceso, antes del `if` y del `case` |
| `identifier "abierta" already used for a declaration` | Un estado se llama igual que un puerto (`ABIERTA` y `abierta`): VHDL no distingue mayúsculas | Cambia el nombre del estado (`ABIERTO`) o el del puerto (`luz_verde`) |
| La FSM avanza varias veces con una sola tecla | El pulso de `tecla_valida` dura más de un ciclo (`CICLOS_PULSO > 1`, o `ns_por_paso` mayor que el periodo en la placa) | Un evento = un ciclo: `CICLOS_PULSO := 1` y `ns_por_paso` igual a `periodo_ns` |
| En Surfer no aparecen `estado` ni `estado_sig` | Están dentro del diseño, no en el testbench | En **Scopes**, despliega `cerradura_tb` y haz clic en `dut` |
| El semáforo se queda en verde: `verde: se esperaban 5 ciclos, pero el circuito sigue en verde despues de 6 ciclos` | Falta la [lógica de siguiente estado](../glosario/05-maquinas-de-estados.md#estado-siguiente) (o está pegada en otro hueco): `estado_sig` nunca cambia | Pega el bloque del paso 5 debajo de `-- --- PASO 5` |
| El semáforo dura un ciclo de más en cada luz | Comparar `cuenta = T_VERDE` en lugar de `T_VERDE - 1` (`cuenta` empieza en 0) | Compara con `T - 1` |
| `architecture "sim" of "cerradura_tb" is obsoleted by entity "cerradura"` | Has reanalizado solo el diseño | Reanaliza también el testbench: `ghdl -a … cerradura.vhd cerradura_tb.vhd` |
| `port is already allocated` o `Address already in use` | Otra placa sigue abierta en el 8080 | `Ctrl+C` en la terminal de la otra placa |

## Conclusiones

### Qué es una FSM de Moore

Un registro que guarda **lo que el circuito recuerda** (el estado), una lógica combinacional que decide
**a dónde ir** en el próximo flanco y una salida que depende **solo del estado**. En la cerradura, cuatro
estados en 2 flip-flops recuerdan cuántas teclas correctas llevas; en el semáforo, tres estados y un
contador recuerdan qué luz toca y cuánto lleva encendida.

```mermaid
flowchart LR
    E[tecla_valida, tecla] --> SIG[siguiente<br/>process all]
    SIG -- estado_sig --> REG[registro<br/>process clk]
    REG -- estado --> SIG
    REG -- estado --> SAL[abierta]
```

### Cómo debe ser

| Requisito | En el lab |
|-----------|-----------|
| Estados con nombre (tipo enumerado), distintos de los puertos | `ESPERA`, `UNO`, `DOS`, `ABIERTO`; el estado `ABIERTA` no compila |
| Un solo proceso con reloj, que guarda el estado (y el contador) | `registro`: `estado <= estado_sig` en cada flanco |
| Lógica de siguiente estado con `process (all)` y valor por defecto | `estado_sig <= estado;` primero; sin él, latch |
| Salida de Moore: solo del estado | `abierta` sube en el flanco de 55 ns, con `estado = abierto` |
| Cada evento dura un ciclo | `CICLOS_PULSO = 1`; `ns_por_paso = periodo_ns` en la placa |
| Los tiempos, con un contador y generics, no con otro reloj | Semáforo: 5/2/4 ciclos en el testbench, 90/30/90 en la placa, el mismo VHDL |
| Un testbench que dice esperado y obtenido | `1-2-3: se esperaba abierta=1, pero el circuito da abierta=0` |

### Dónde se rompe y cómo lo has detectado

| Fallo | Cómo lo has visto | Qué provoca |
|-------|-------------------|-------------|
| Sin `estado_sig <= estado;` | El `assert` de 1-2-3 a 66 ns; en Surfer, `estado` vuelve a `espera` a 25 ns; `ghdl --synth`: `latch infered` | La cerradura se olvida de cada tecla en el ciclo siguiente |
| Pulso de tecla de 2 ciclos | `CICLOS_PULSO := 2`: el `assert` de 1-2-3 a 96 ns; en la placa, con `ns_por_paso: 20`, `abierta` no se enciende | La FSM cuenta la misma tecla dos veces y avanza de más |
| Estado con el nombre de un puerto | `identifier "abierta" already used for a declaration` | No compila |
| La especificación no cubre un caso (1-1-2-3, 1-2-1-2-3) | El caso documentado en el testbench y el reto | La cerradura no abre con un código correcto tecleado con un error delante |

### Cómo se perfecciona

- **Primero el diagrama, después el código**: cada flecha es una rama del `case`; cada estado tiene que
  saber a dónde ir con **cada** entrada posible (lo que el reto deja a medias con 1-2-1-2-3).
- **Pulsos de un ciclo en la entrada**: en una placa real, el botón pasa por un sincronizador, un
  antirrebote y un detector de flanco antes de llegar a la FSM.
- **Generics para los tiempos**: pocos ciclos para simular, los reales para la placa, sin tocar el
  diseño.
- **Un comportamiento nuevo, primero en el testbench**: que falle, y después el diseño que lo hace pasar.
- **Mirar la síntesis**: `ghdl --synth` avisa de los latches y enseña la codificación que ha elegido.

### En una frase

> 🔑 Una FSM de Moore es un [registro de estado](../glosario/05-maquinas-de-estados.md#registro-de-estado) con nombre, una lógica de siguiente estado con su valor
> por defecto y una salida que solo mira el estado; y cada evento que la hace avanzar tiene que durar un
> ciclo.
