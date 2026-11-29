# Simulación y testbench

[← Página anterior](README.md) · [Siguiente página →](01-lab-casos-dirigidos-y-exhaustivos.md)

Sin placa física, la simulación es la única forma de saber si un diseño hace lo que debe. Y simular no
basta: hay que **comprobar** lo que sale, en todos los casos que importan y cada vez que se cambia algo.
Esta página explica cómo simula [GHDL](../glosario/01-diseno-digital.md#ghdl), cómo es un [testbench](../glosario/01-diseno-digital.md#testbench) que se comprueba solo y cómo se eligen los casos.
Los labs del módulo lo practican con un sumador, un servo y un diseño que te entrega otro equipo.

## Introducción a la simulación

### Simular no es emular

GHDL no ejecuta tu VHDL como un programa ni imita un chip concreto: **calcula** qué valor tiene cada señal
en cada instante, siguiendo las reglas del lenguaje. VHDL describe hardware, no un programa: un `process`
no «se ejecuta de arriba abajo una vez», sino que se **reevalúa** cada vez que cambia algo a lo que es
sensible, y todos los procesos y [asignaciones concurrentes](../glosario/02-lenguaje-vhdl.md#asignacion-concurrente) funcionan a la vez.

### El tiempo salta de evento en evento

Un **[evento](../glosario/06-simulacion.md#simulacion-por-eventos)** es un cambio de valor en una señal. El simulador no avanza el tiempo de nanosegundo en
nanosegundo: mantiene una lista de lo que tiene que pasar y en qué instante, y **salta** al siguiente
instante en el que hay algo.

```text
tiempo simulado:   0 ns ───────► 10 ns ───────► 20 ns ───────► 30 ns
                   │             │              │              │
                   a<=0 b<=0     a<=0 b<=1      a<=1 b<=0      ...
                   (el testbench espera con wait for T entre medias: ahí no pasa nada)
```

Entre dos eventos no se calcula nada. Por eso un testbench de 143 casos de 10 ns simula 1440 ns en una
fracción de segundo, y un servo de 3,6 ms simulados tarda alrededor de un segundo real: lo que cuesta es el
número de eventos, no el tiempo simulado.

> [!IMPORTANT]
> **El tiempo solo avanza con `wait`.** Un proceso de testbench se queda en el mismo instante hasta que llega
> a un `wait for 10 ns`, un `wait until rising_edge(clk)` o un `wait;` (esperar para siempre). Si asignas
> `a <= '1'` y, sin esperar, miras la salida, todavía tiene el valor de antes.

### Ciclos delta: el mismo instante, varios pasos

Cuando una señal cambia, las que dependen de ella se recalculan, y eso puede cambiar otras. Todo ocurre
**en el mismo instante simulado**, en pasos sucesivos que se llaman **[ciclos delta](../glosario/06-simulacion.md#ciclo-delta)**. En un sumador de 3 bits
con el acarreo en cadena, el resultado de `2 + 1 + 1` se va formando columna a columna, sin que avance el [reloj](../glosario/04-secuencial.md#reloj).
La [placa virtual](../glosario/01-diseno-digital.md#placa-virtual) registra cada cambio con su instante, y lo enseña tal cual:

```text
{'t': 3920.0, 'v': {'a': 2, 'b': 1, 'cin': 1, 'cout': 0, 's': 2}}
{'t': 3920.0, 'v': {'a': 2, 'b': 1, 'cin': 1, 'cout': 0, 's': 0}}
{'t': 3920.0, 'v': {'a': 2, 'b': 1, 'cin': 1, 'cout': 0, 's': 4}}
```

Tres valores de `s` (2, 0 y 4) con el mismo `t`: son tres ciclos delta. El acarreo de la columna 0 llega a
la 1, y el de la 1 a la 2. El valor que cuenta es el último: 4. Un `wait for T` en el testbench deja que
terminen todos los ciclos delta antes de comprobar nada.

### Las ondas son una grabación

Con `--wave=build/wave.ghw`, GHDL guarda en un fichero todos los cambios de todas las señales mientras simula.
[Surfer](../surfer.md) solo **enseña** esa grabación: no es algo vivo. Si cambias el VHDL, vuelves a simular y
vuelves a abrir el fichero. Lo que está en marcha mientras lo miras es la [placa virtual](../placa-virtual.md).

| Herramienta | Qué es | Para qué |
|-------------|--------|----------|
| `ghdl -r` + `assert` | La simulación que se comprueba sola | **Garantizar** que el diseño cumple, en todos los casos, cada vez |
| [Surfer](../glosario/01-diseno-digital.md#surfer) | La grabación de la simulación | **Entender** qué pasa y en qué instante |
| Placa virtual | Una simulación en vivo, con interruptores y LEDs | **Jugar** con el diseño |

## Estructura de un testbench

Un **testbench** («banco de pruebas») es un fichero VHDL que no se sintetiza: es el mundo exterior del diseño.
Genera las entradas, mira las salidas y las compara con lo esperado. El diseño que prueba se llama **[DUT](../glosario/06-simulacion.md#dut)**
(*Device Under Test*).

```mermaid
flowchart LR
  subgraph tb["entity x_tb (sin puertos)"]
    E["proceso de estímulos<br/>probar(...), wait for T,<br/>assert ... report ..."]
    R["reloj<br/>clk #60;= not clk after T/2"]
    DUT["dut: entity work.x"]
    E -- "señales de entrada" --> DUT
    R -- clk --> DUT
    DUT -- "señales de salida" --> E
  end
```

Las piezas, con el testbench del sumador completo de la demo del módulo:

```vhdl
entity sumador_completo_tb is   -- 1. sin puertos: el testbench es el mundo exterior
end entity sumador_completo_tb;

architecture sim of sumador_completo_tb is
  constant T : time := 10 ns;   -- 2. duración de cada caso
  signal a, b, cin, s, cout : std_logic;   -- 3. una señal por patilla del diseño
begin

  dut: entity work.sumador_completo   -- 4. la instancia del diseño que se prueba
    port map (a => a, b => b, cin => cin, s => s, cout => cout);

  estimulos: process            -- 5. el proceso que mueve las entradas y comprueba
    procedure probar(va, vb, vcin, ecout, es : std_logic) is
    begin
      a <= va; b <= vb; cin <= vcin;
      wait for T;               -- el tiempo solo avanza con wait
      assert cout = ecout and s = es
        report "...: se esperaba ..., pero el circuito da ..." severity error;
    end procedure;
  begin
    probar('0', '0', '0', '0', '0');  -- 0 + 0 + 0 = 0   00
    -- ... el resto de casos ...
    wait for T;                 -- 6. deja visible el último caso en las ondas
    report "sumador_completo: 8 casos OK";
    std.env.finish;             -- 7. fin de la simulación
  end process estimulos;

end architecture sim;
```

| Pieza | Para qué |
|-------|----------|
| Entidad sin puertos | El testbench no se conecta a nada: es el nivel más alto |
| `constant T` | Un solo sitio para la duración de cada caso |
| Señales | Los cables que van a las patillas del diseño |
| [Instancia](../glosario/07-buenas-practicas.md#instancia) `dut` | El diseño que se prueba, conectado por `port map` |
| Proceso de estímulos con `probar` | Aplica un caso, espera, compara y avisa con un mensaje claro |
| Reloj (en secuenciales) | `signal clk : std_logic := '0';` y `clk <= not clk after T/2 when not fin;`. Sin el valor inicial, `not 'U'` es `'U'` y el reloj nunca oscila |
| `wait for T` final | Sin él, el último caso no se ve en las ondas |
| `std.env.finish` (o `fin <= true; wait;`) | Termina la simulación. Con el reloj parado y sin eventos pendientes, también termina sola |

## Autocomprobación: `assert`, `report` y `severity`

Un testbench **[autocomprobado](../glosario/06-simulacion.md#testbench-autocomprobado)** no necesita que nadie mire las ondas: compara él mismo y avisa.

```vhdl
assert condicion                      -- lo que DEBE ser verdad
  report "mensaje si no lo es"        -- qué se esperaba y qué ha salido
  severity error;                     -- cuánto de grave es
```

| `severity` | Uso |
|------------|-----|
| `note` | Información (es lo que usa `report` solo) |
| `warning` | Algo raro que no invalida el resultado |
| `error` | El diseño no cumple: es lo que usan los testbenches del curso |
| `failure` | Error grave: GHDL para siempre |

`report "texto";` sin `assert` es el `echo` de VHDL: escribe en la terminal con `severity note`. Ni los
`report` ni los `assert` se ven en Surfer: salen en la terminal.

### `--assert-level=error`: sin él, el fallo no cuenta

Por defecto, GHDL **avisa** de un `assert … severity error`, **sigue** simulando y termina con código 0. Esta
es la demo del módulo con un error metido a propósito en el sumador completo (`c1 and c2` en vez de `c1 or c2`),
simulada sin y con la opción:

```text
$ ghdl -r --std=08 --workdir=build sumador_completo_tb ; echo $?
sumador_completo_tb.vhd:25:7:@40ns:(assertion error): a=0 b=1 cin=1: se esperaba 10, pero el circuito da 00
sumador_completo_tb.vhd:25:7:@60ns:(assertion error): a=1 b=0 cin=1: se esperaba 10, pero el circuito da 00
sumador_completo_tb.vhd:25:7:@70ns:(assertion error): a=1 b=1 cin=0: se esperaba 10, pero el circuito da 00
sumador_completo_tb.vhd:25:7:@80ns:(assertion error): a=1 b=1 cin=1: se esperaba 11, pero el circuito da 01
sumador_completo_tb.vhd:43:5:@90ns:(report note): sumador_completo: 8 casos OK
simulation finished @90ns
0

$ ghdl -r --std=08 --workdir=build sumador_completo_tb --assert-level=error ; echo $?
sumador_completo_tb.vhd:25:7:@40ns:(assertion error): a=0 b=1 cin=1: se esperaba 10, pero el circuito da 00
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

Sin la opción, cuatro fallos, «8 casos OK» y código **0**. Un script, un `make test` o una integración
continua que mire el [código de salida](../glosario/06-simulacion.md#assert-level) daría el diseño por bueno: es un CI **engañoso**. Con
`--assert-level=error`, para en el primer fallo y sale con **1**. Por eso todos los comandos del curso la
llevan ([ficha de `ghdl -r`](../comandos-lab.md#ghdl-r)).

Simular **sin** la opción tiene un uso: **diagnosticar**, ver todos los fallos de una pasada para buscar el
[patrón](../glosario/06-simulacion.md#patron-de-fallo). Para **garantizar**, siempre con ella.

### Mensajes que dicen esperado y obtenido

Un mensaje «falla el caso 3» obliga a abrir las ondas. Uno que dice **qué entrada, qué se esperaba y qué ha
salido** a menudo basta para encontrar el error. Así encontró David solo su error en el servo:

```text
(assertion error): pos 0: se esperaba ancho 1000 us y periodo 20000 us, pero se mide ancho 2000 us y periodo 20000 us
(assertion error): pos 15: se esperaba ancho 2000 us y periodo 20000 us, pero se mide ancho 3000 us y periodo 20000 us
```

La diferencia es +1000 en todas las posiciones: el error no depende de `pos`, así que está en la base de la
fórmula. El lab [M06-02](02-lab-medir-tiempos.md) lo reproduce.

## Casos de prueba

| Tipo | Qué es | Cuándo |
|------|--------|--------|
| **[Dirigidos](../glosario/06-simulacion.md#caso-dirigido)** | Casos elegidos a mano, cada uno con una razón, y su resultado escrito al lado | Siempre: documentan la intención y dan el mensaje más claro |
| **Exhaustivos** con **[modelo de referencia](../glosario/06-simulacion.md#modelo-de-referencia)** | Un bucle recorre todas las combinaciones; un modelo calcula lo esperado de otra forma (con enteros, contando…) | Cuando caben: n bits de entrada son 2ⁿ casos |
| **Aleatorios** | Entradas al azar, muchas, contra el modelo | Cuando no caben todas (p. ej. un sumador de 32 bits: 2⁶⁵ combinaciones) |
| **[Esquinas](../glosario/06-simulacion.md#caso-limite) y límites** | Los valores extremos y los que cambian de comportamiento: 0, el máximo, todos a 1, un solo 1, [fuera de rango](../glosario/02-lenguaje-vhdl.md#entero-con-rango) | Siempre: es donde se esconden los errores |

Cuántas combinaciones caben:

| Entradas | Combinaciones | A 10 ns por caso |
|----------|---------------|------------------|
| Sumador de 3 bits (`a`, `b`, `cin`): 7 bits | 128 | 1,28 µs simulados |
| [Comparador](../glosario/03-combinacional.md#comparador) de 4 bits (`a`, `b`): 8 bits | 256 | 2,56 µs |
| Sumador de 8 bits con `cin`: 17 bits | 131 072 | 1,3 ms |
| Sumador de 16 bits con `cin`: 33 bits | unos 8600 millones | Ya no: aleatorios y esquinas |

El modelo de referencia no debe repetir el diseño: si el diseño suma con puertas, el modelo suma con
enteros (`va + vb + vc`). Si los dos se hacen igual, se equivocan igual.

## El testbench es la especificación

El testbench dice **qué debe hacer** el diseño. Cuando falla, se arregla el diseño, no el test. A David le
pasó al revés: cambió un `and` por un `or` en el sumador, el testbench falló, y «arregló» los valores
esperados del testbench para que pasara. Quedó un testbench que certificaba un sumador que no suma.

Solo se cambia un testbench cuando cambia la especificación (te piden otra cosa), nunca para que un diseño
pase.

## Cobertura: contar lo que se prueba

Un testbench que pasa no dice nada si no se sabe **qué** prueba. Uno sin casos dice «OK» igual. La forma más
sencilla de [cobertura](../glosario/06-simulacion.md#cobertura) es **contar** los casos comprobados y comprobar la cuenta al final:

```vhdl
    assert casos = DIRIGIDOS + 256
      report "se esperaban " & to_string(DIRIGIDOS + 256) & " casos y se han probado " & to_string(casos)
      severity error;
```

Las herramientas profesionales van más lejos (**cobertura funcional**: «¿he probado alguna vez `a = b`?, ¿y
el [desbordamiento](../glosario/04-secuencial.md#desbordamiento)?»), pero la idea es la misma: el testbench demuestra que ha probado lo que promete.

## Más allá de este curso

Los testbenches del curso son VHDL puro, con `assert`. En proyectos grandes se usan bibliotecas y marcos
que automatizan lo mismo:

| Herramienta | Qué aporta |
|-------------|------------|
| **OSVVM** | Biblioteca VHDL: aleatorios con restricciones, cobertura funcional, informes |
| **UVVM** | Biblioteca VHDL: comprobaciones, registros de fallos y modelos de buses estándar |
| **cocotb** | Testbenches escritos en Python que mueven la simulación de GHDL (la placa virtual del curso usa cocotb por dentro) |

El concepto no cambia: estímulos, modelo de referencia, comprobación con esperado y obtenido, y cobertura.
