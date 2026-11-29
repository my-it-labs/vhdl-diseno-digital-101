# Máquinas de estados

[← Página anterior](README.md) · [Siguiente página →](01-lab-cerradura.md)

Un [contador](../glosario/04-secuencial.md#contador) sabe contar; una cerradura con código tiene que **acordarse** de qué teclas le han llegado
y **decidir** qué hacer con la siguiente. Ese «acordarse y decidir» es una **[máquina de estados finitos](../glosario/05-maquinas-de-estados.md#maquina-de-estados)**
(FSM, *Finite State Machine*): la forma estándar de describir en hardware cualquier problema de control,
desde un semáforo hasta el receptor de un puerto serie. Esta página explica qué es, cómo se dibuja y
cómo se pasa del dibujo al VHDL.

## Concepto de FSM

Una FSM es un [circuito secuencial](../glosario/01-diseno-digital.md#combinacional-secuencial) que en cada momento está en **uno** de un número finito de **estados**.

| Pieza | Qué es | En una cerradura 1-2-3 |
|-------|--------|------------------------|
| **Estado** | Lo que el circuito **recuerda** del pasado: todo lo que necesita saber para decidir | «No llevo nada», «llevo el 1», «llevo 1-2», «abierta» |
| **Entradas** | Lo que llega de fuera en cada ciclo | La tecla pulsada y el pulso que dice «hay tecla nueva» |
| **[Transición](../glosario/05-maquinas-de-estados.md#transicion)** | El paso de un estado a otro, que ocurre **en el flanco de [reloj](../glosario/04-secuencial.md#reloj)** si se cumple una condición de las entradas | Estando en «llevo el 1», llega un 2 → «llevo 1-2» |
| **Salidas** | Lo que el circuito hace hacia fuera | La señal que abre el pestillo |

Por dentro, una FSM son siempre tres bloques: un **[registro](../glosario/04-secuencial.md#registro)** ([flip-flops](../glosario/04-secuencial.md#flip-flop-d)) que guarda el estado, una
**[lógica de siguiente estado](../glosario/05-maquinas-de-estados.md#estado-siguiente)** (combinacional) que mira el estado y las entradas y decide a qué estado
toca ir, y una **lógica de salida** que calcula las salidas.

```mermaid
flowchart LR
    E[Entradas] --> SIG[Lógica de<br/>siguiente estado<br/>combinacional]
    SIG -- estado_sig --> REG[Registro de estado<br/>flip-flops]
    CLK[clk, rst] --> REG
    REG -- estado --> SIG
    REG -- estado --> SAL[Lógica de salida]
    E -. solo en Mealy .-> SAL
    SAL --> S[Salidas]
```

> [!NOTE]
> El estado vive en flip-flops, así que **solo cambia en el flanco de reloj**. Entre flanco y flanco,
> la lógica combinacional ya ha calculado `estado_sig`, el estado al que se irá en el próximo flanco.
> Es el mismo [diseño síncrono](../glosario/04-secuencial.md#diseno-sincrono) de siempre: un registro y la lógica que calcula lo que guardará.

## Moore frente a Mealy

Hay dos formas de calcular las salidas, y se distinguen por **de qué dependen**.

| | **[Moore](../glosario/05-maquinas-de-estados.md#moore)** | **[Mealy](../glosario/05-maquinas-de-estados.md#mealy)** |
|---|-----------|-----------|
| La salida depende de… | Solo del **estado** | Del **estado y de las entradas** |
| Cuándo cambia la salida | En el flanco, cuando cambia el estado | En cuanto cambia una entrada, sin esperar al flanco |
| Retraso | Un ciclo más tarde que la entrada que la provoca | En el mismo ciclo |
| Estados que necesita | A veces uno más (un estado «la salida está a 1») | Menos |
| Fallos espurios | La salida sale limpia del registro | Un pico en una entrada pasa a la salida |
| En VHDL | `abierta <= '1' when estado = ABIERTO else '0';` | `pulso <= '1' when estado = SUELTO and boton = '1' else '0';` |
| En el curso | La cerradura y el semáforo | Solo como comparación |

En el [diagrama de estados](../glosario/05-maquinas-de-estados.md#diagrama-de-estados), una salida de Moore se escribe **dentro del estado**; una de Mealy, **en la
flecha** de la transición (`entrada / salida`).

> [!TIP]
> Si dudas, empieza por Moore: la salida es más fácil de leer (mira el estado y ya sabes qué vale) y
> no tiene caminos combinacionales de la entrada a la salida.

## Diagramas de estados

Antes de escribir VHDL, una FSM se **dibuja**: un círculo por estado, una flecha por transición con su
condición, y la flecha de entrada al estado inicial (el del reset). Este es el diagrama de la cerradura
1-2-3 del lab (Moore: `abierta` vale 1 solo en `ABIERTO`):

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

Todas las flechas ocurren solo en un flanco en el que `tecla_valida = 1`. Si no hay tecla nueva, la
máquina **se queda** donde está: esas flechas «a sí misma» no se dibujan para no llenar el diagrama,
pero existen, y en VHDL hay que escribirlas (ver abajo, el [valor por defecto](../glosario/03-combinacional.md#valor-por-defecto)).

El mismo diagrama en forma de **[tabla de transiciones](../glosario/05-maquinas-de-estados.md#tabla-de-transiciones)**, que es casi el `case` del VHDL:

| Estado actual | Condición (con `tecla_valida = 1`) | Estado siguiente | `abierta` |
|---------------|------------------------------------|------------------|-----------|
| `ESPERA` | `tecla = 1` | `UNO` | 0 |
| `ESPERA` | otra tecla | `ESPERA` | 0 |
| `UNO` | `tecla = 2` | `DOS` | 0 |
| `UNO` | otra tecla | `ESPERA` | 0 |
| `DOS` | `tecla = 3` | `ABIERTO` | 0 |
| `DOS` | otra tecla | `ESPERA` | 0 |
| `ABIERTO` | cualquiera | `ABIERTO` | 1 |
| cualquiera | `tecla_valida = 0` | el mismo | (la del estado) |

## Del diagrama al VHDL

### Un tipo enumerado para los estados

Los estados se declaran como un **[tipo enumerado](../glosario/05-maquinas-de-estados.md#tipo-enumerado)**: una lista de nombres. El código habla de `ESPERA`
y `UNO`, no de `"00"` y `"01"`, y las ondas enseñan el nombre.

```vhdl
type tipo_estado is (ESPERA, UNO, DOS, ABIERTO);   -- un nombre por estado
signal estado, estado_sig : tipo_estado;           -- el actual y el del próximo flanco
```

> [!WARNING]
> VHDL **no distingue mayúsculas de minúsculas**: un estado `ABIERTA` y un puerto `abierta` son el
> mismo nombre y no compila (`identifier "abierta" already used for a declaration`). Por eso el estado
> es `ABIERTO` y la salida, `abierta`; en el semáforo, los estados son `VERDE`, `AMBAR`, `ROJO` y las
> salidas, `luz_verde`, `luz_ambar`, `luz_roja`.

### El modelo de dos procesos (y la salida)

Cada bloque del dibujo de arriba es un trozo de VHDL:

```vhdl
-- 1) Registro de estado (secuencial): flip-flops, solo cambian en el flanco
registro: process (clk)
begin
  if rising_edge(clk) then
    if rst = '1' then
      estado <= ESPERA;                    -- estado inicial
    else
      estado <= estado_sig;                -- en cada flanco, el estado pasa a ser el siguiente
    end if;
  end if;
end process registro;

-- 2) Lógica de siguiente estado (combinacional): el diagrama, flecha a flecha
siguiente: process (all)
begin
  estado_sig <= estado;                    -- POR DEFECTO: quedarse (las flechas a sí mismo)
  if tecla_valida = '1' then
    case estado is
      when ESPERA  => if tecla = x"1" then estado_sig <= UNO; else estado_sig <= ESPERA; end if;
      -- … un when por estado
      when ABIERTO => null;
    end case;
  end if;
end process siguiente;

-- 3) Salida (Moore): solo depende del estado
abierta <= '1' when estado = ABIERTO else '0';
```

- `process (all)` ([VHDL-2008](../glosario/02-lenguaje-vhdl.md#vhdl-2008)) hace el proceso sensible a **todo lo que lee**: si te olvidas una señal
  en la [lista de sensibilidad](../glosario/03-combinacional.md#lista-de-sensibilidad), la simulación y el circuito dejan de coincidir.
- El `case` tiene un `when` por estado: es la tabla de transiciones.
- **`estado_sig <= estado;` al principio** es el valor por defecto. En un [proceso combinacional](../glosario/03-combinacional.md#proceso-combinacional), si
  alguna rama no asigna `estado_sig` (aquí, cuando `tecla_valida = 0`), la señal tiene que «acordarse»
  de su valor anterior: eso es un **[latch](../glosario/03-combinacional.md#latch)**, una memoria sin reloj que nadie quería. Con el valor por
  defecto, todas las ramas asignan y el proceso es combinacional de verdad. Sin él, `ghdl --synth` se
  niega a sintetizar: `latch infered for net "estado_sig"`.

### El modelo de un proceso

También se puede escribir todo en un único proceso con reloj: el `case` va dentro del `rising_edge` y
asigna directamente `estado`.

```vhdl
fsm: process (clk)
begin
  if rising_edge(clk) then
    if rst = '1' then
      estado <= ESPERA;
    elsif tecla_valida = '1' then
      case estado is
        when ESPERA => if tecla = x"1" then estado <= UNO; else estado <= ESPERA; end if;
        -- …
      end case;
    end if;
  end if;
end process fsm;
```

Es más corto y no puede generar latches (todo lo de dentro son flip-flops), pero no tienes `estado_sig`
para mirar en las ondas, y una salida escrita dentro del proceso sale **un ciclo más tarde** (también
es un flip-flop). El curso usa el de [dos procesos](../glosario/05-maquinas-de-estados.md#modelo-de-dos-procesos): cada bloque del dibujo se ve en el código.

## Codificación de estados

En el circuito, cada estado es un número guardado en flip-flops. Cómo se numeran es la **[codificación](../glosario/05-maquinas-de-estados.md#codificacion-de-estados)**:

| Estado | Binaria (2 FF) | One-hot (4 FF) | Gray (2 FF) |
|--------|----------------|----------------|-------------|
| `ESPERA` | `00` | `0001` | `00` |
| `UNO` | `01` | `0010` | `01` |
| `DOS` | `10` | `0100` | `11` |
| `ABIERTO` | `11` | `1000` | `10` |
| Para qué | Menos flip-flops | Lógica más simple y rápida: un bit por estado (típico en FPGA) | Entre estados seguidos cambia un solo bit |

Con un tipo enumerado **no la eliges tú: la decide la [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis)**. `ghdl --synth` de la cerradura la
codifica en binario, en el orden en que escribiste los estados (`estado == 2'b00` es `ESPERA`, …,
`2'b11` es `ABIERTO`); otra herramienta de síntesis de FPGA puede elegir one-hot para el mismo VHDL.
El comportamiento es el mismo: por eso se escribe con nombres.

## Problemas de control típicos

Casi cualquier cosa que «sigue unos pasos» es una FSM:

| Problema | Estados | Qué hace avanzar la máquina |
|----------|---------|-----------------------------|
| **Cerradura con código** | Cuántas teclas correctas lleva | Cada tecla (un [pulso de un ciclo](../glosario/05-maquinas-de-estados.md#pulso-de-un-ciclo)) |
| **Semáforo** | Verde, ámbar, rojo | El **tiempo**: un contador cuenta ciclos dentro de cada estado |
| **Protocolo serie** (UART) | Reposo, bit de inicio, datos, parada | Un contador de bits y el reloj de bit |
| **Pulsador** que da un pulso por pulsación | Suelto, flanco, mantenido | El botón |
| **Máquina expendedora**, ascensor | Crédito acumulado, planta y sentido | Monedas, botones, sensores |

El semáforo enseña algo nuevo: una FSM que avanza **con el tiempo** no necesita otro reloj. Lleva un
contador que cuenta ciclos en el estado actual y la transición se dispara cuando el contador llega a
la duración: «un solo reloj; los tiempos se hacen con [enables](../glosario/04-secuencial.md#enable) y contadores».

## Pulsos de un ciclo

Una FSM **evalúa sus entradas en cada flanco**. Si la cerradura tiene la condición «`tecla_valida = 1`
y `tecla = 1` → avanzar», y la tecla le llega durante 3 ciclos, la condición se cumple **3 veces**:

| Flanco | `tecla_valida` | `tecla` | Estado antes → después |
|--------|----------------|---------|------------------------|
| 1 | 1 | 1 | `ESPERA` → `UNO` |
| 2 | 1 | 1 | `UNO` → `ESPERA` (un 1 no es el 2 que esperaba) |
| 3 | 1 | 1 | `ESPERA` → `UNO` |

Una pulsación humana dura millones de ciclos de reloj. Por eso, todo lo que «cuenta eventos» necesita
que cada evento dure **exactamente un ciclo**: un pulso. Quien lo fabrica puede ser otra FSM pequeña (un
[detector de pulsación](../glosario/05-maquinas-de-estados.md#detector-de-pulsacion): el pulso sale solo en el primer ciclo del botón pulsado) o, en la [placa virtual](../glosario/01-diseno-digital.md#placa-virtual),
el propio teclado, que envía la tecla y su pulso de un paso a la vez.

> 🔑 Una FSM es un registro que guarda **lo que el circuito recuerda** y una lógica que decide **a dónde
> ir** en el próximo flanco; se dibuja, se pasa a una tabla y se escribe con un tipo enumerado y dos
> procesos.
