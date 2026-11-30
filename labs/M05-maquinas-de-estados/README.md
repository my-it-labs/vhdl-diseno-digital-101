# M05 — Máquinas de estados

[← Página anterior](../M04-diseno-secuencial/03-lab-temporizacion.md) · [Siguiente página →](00-maquinas-de-estados.md)

Con [flip-flops](../glosario/04-secuencial.md#flip-flop-d) y [contadores](../glosario/04-secuencial.md#contador) ya sabes guardar y contar. Este módulo da el paso a **controlar**: pasar de
un problema de control (una cerradura con código, un semáforo) a un **[diagrama de estados](../glosario/05-maquinas-de-estados.md#diagrama-de-estados)**, y de ahí a
una **[máquina de estados](../glosario/05-maquinas-de-estados.md#maquina-de-estados) de [Moore](../glosario/05-maquinas-de-estados.md#moore)** en VHDL con un [tipo enumerado](../glosario/05-maquinas-de-estados.md#tipo-enumerado) y [dos procesos](../glosario/05-maquinas-de-estados.md#modelo-de-dos-procesos). Es el patrón con el que
se describe casi todo lo que «sigue unos pasos» en un circuito digital.

## Qué aprenderás

- Dibujar el diagrama de estados de un problema de control y convertirlo en una [tabla de transiciones](../glosario/05-maquinas-de-estados.md#tabla-de-transiciones).
- Escribir una FSM de Moore con un tipo enumerado, un [registro de estado](../glosario/05-maquinas-de-estados.md#registro-de-estado) y una [lógica de siguiente estado](../glosario/05-maquinas-de-estados.md#estado-siguiente)
  con `process (all)` y su [valor por defecto](../glosario/03-combinacional.md#valor-por-defecto).
- Ver los estados por su nombre en las ondas y distinguir `estado` (lo que hay) de `estado_sig` (lo que
  habrá en el próximo flanco).
- Reconocer un [latch](../glosario/03-combinacional.md#latch) en una FSM y por qué cada evento de entrada tiene que durar un ciclo.
- Hacer que una FSM avance con el tiempo, con un contador y duraciones en [generics](../glosario/04-secuencial.md#generic).

## Teoría

Una **máquina de estados finitos** (FSM) es un [registro](../glosario/04-secuencial.md#registro) que guarda lo que el circuito **recuerda**
(el estado), una lógica combinacional que decide el **siguiente estado** a partir del estado y las
entradas, y una lógica de **salida**. En una FSM de **Moore**, la salida depende solo del estado; en una de
**[Mealy](../glosario/05-maquinas-de-estados.md#mealy)**, también de las entradas. La explicación completa, con el diagrama de la cerradura en Mermaid,
la tabla de [transiciones](../glosario/05-maquinas-de-estados.md#transicion), el modelo de dos procesos y la [codificación de estados](../glosario/05-maquinas-de-estados.md#codificacion-de-estados), está en
[00 — Máquinas de estados](00-maquinas-de-estados.md).

| Pieza | En VHDL |
|-------|---------|
| Los estados | `type tipo_estado is (ESPERA, UNO, DOS, ABIERTO);` |
| El registro de estado | Un `process (clk)` con `estado <= estado_sig;` en el flanco |
| La lógica de siguiente estado | Un `process (all)` que empieza con `estado_sig <= estado;` y sigue con un `case` |
| La salida de Moore | `abierta <= '1' when estado = ABIERTO else '0';` |

> [!NOTE]
> Una FSM evalúa sus entradas **en cada flanco**. Si una entrada que significa «ha ocurrido algo» dura
> varios ciclos, la FSM lo cuenta varias veces. Por eso los eventos le llegan como **[pulsos de un ciclo](../glosario/05-maquinas-de-estados.md#pulso-de-un-ciclo)**.

### Bloque M05-01 — FSM de Moore: estado, transición y salida

**Teoría justa.** Cada flanco, el registro copia `estado_sig` en `estado`. La salida de Moore solo mira
`estado`, así que cambia en el flanco y no antes. Un botón humano está pulsado millones de ciclos; para
que una FSM reciba **un** evento por pulsación, otra FSM pequeña, un **[detector de pulsación](../glosario/05-maquinas-de-estados.md#detector-de-pulsacion)**, convierte
el botón mantenido en un pulso de un ciclo: estados `SUELTO`, `FLANCO` (la salida `pulso` vale 1) y
`MANTENIDO`.

```mermaid
stateDiagram-v2
    [*] --> SUELTO : rst
    SUELTO --> FLANCO : boton = 1
    FLANCO --> MANTENIDO : boton = 1
    FLANCO --> SUELTO : boton = 0
    MANTENIDO --> SUELTO : boton = 0
    note right of FLANCO : pulso = 1
```

**Demostración: un botón de 4 ciclos, un pulso de 1 ciclo.** Qué se demuestra: que una FSM de Moore
pequeña fabrica el pulso de un ciclo que necesitan las demás. Lo que se deja para el lab: qué le pasa a
una FSM cuando el pulso dura más.

**1 — El diseño.** El ejercicio está en `ejercicios/M05-00-detector-pulsacion/`. En
[`detector.vhd`](../../ejercicios/M05-00-detector-pulsacion/detector.vhd), la lógica de siguiente
estado es el diagrama, flecha a flecha, y la salida es de Moore:

```vhdl
  siguiente: process (all)
  begin
    estado_sig <= estado;                            -- por defecto: quedarse
    case estado is
      when SUELTO    => if boton = '1' then estado_sig <= FLANCO;    end if;
      when FLANCO    => if boton = '1' then estado_sig <= MANTENIDO; else estado_sig <= SUELTO; end if;
      when MANTENIDO => if boton = '0' then estado_sig <= SUELTO;    end if;
    end case;
  end process siguiente;

  -- 3) Salida de Moore: solo el estado FLANCO da pulso
  pulso <= '1' when estado = FLANCO else '0';
```

**2 — La simulación.** El [testbench](../glosario/01-diseno-digital.md#testbench) [`detector_tb.vhd`](../../ejercicios/M05-00-detector-pulsacion/detector_tb.vhd)
mantiene `boton = 1` durante 4 ciclos, lo suelta, informa de cada ciclo y comprueba que `pulso` ha valido
1 exactamente un ciclo.

En la carpeta de la demostración:

```bash
cd ejercicios/M05-00-detector-pulsacion
mkdir -p build
```

Analiza `detector.vhd` y `detector_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build detector.vhd detector_tb.vhd
```

Elabora `detector_tb`:

```bash
ghdl -e --std=08 --workdir=build detector_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build detector_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

Fichas: [`ghdl -a`](../comandos-lab.md#ghdl-a) · [`ghdl -e`](../comandos-lab.md#ghdl-e) · [`ghdl -r`](../comandos-lab.md#ghdl-r).

```text
detector_tb.vhd:31:7:@16ns:(report note): ciclo 1: boton=1 pulso=1
detector_tb.vhd:31:7:@26ns:(report note): ciclo 2: boton=1 pulso=0
detector_tb.vhd:31:7:@36ns:(report note): ciclo 3: boton=1 pulso=0
detector_tb.vhd:31:7:@46ns:(report note): ciclo 4: boton=1 pulso=0
detector_tb.vhd:31:7:@56ns:(report note): ciclo 5: boton=0 pulso=0
detector_tb.vhd:31:7:@66ns:(report note): ciclo 6: boton=0 pulso=0
detector_tb.vhd:39:5:@76ns:(report note): detector: 4 ciclos pulsado = 1 pulso OK
simulation finished @76ns
0
```

**Cómo se lee:**

| Ciclo | `boton` | Estado tras el flanco | `pulso` |
|-------|---------|-----------------------|---------|
| 1 | 1 | `FLANCO` | **1** |
| 2–4 | 1 | `MANTENIDO` | 0 |
| 5–6 | 0 | `SUELTO` | 0 |

Cuatro ciclos de botón dan un solo ciclo de pulso. Qué señalar: el pulso aparece **en el flanco** (16 ns
es 1 ns después del flanco de 15 ns), porque la salida sale del estado. En la [placa virtual](../glosario/01-diseno-digital.md#placa-virtual)
(`scripts/placa.sh ejercicios/M05-00-detector-pulsacion`) pasa lo mismo: mientras se mantiene **boton**,
el LED de `pulso` solo parpadea una aguja de 10 ns en el osciloscopio.

```bash
# Desde la raíz del repositorio: el detector en la placa (Ctrl+C para parar)
scripts/placa.sh ejercicios/M05-00-detector-pulsacion
```

**La pregunta que abre el lab:** la cerradura del lab avanza un estado en cada flanco en que
`tecla_valida = 1`. Si la tecla le llegara como el `boton` de esta demostración, mantenida varios
ciclos y sin detector, ¿llegaría a abrirse con 1-2-3?

**Ahora tú: M05-01.** En [Lab — Cerradura con código](01-lab-cerradura.md) lees el testbench de una
cerradura 1-2-3, sigues su diagrama en el código, ves `estado` y `estado_sig` en [Surfer](../glosario/01-diseno-digital.md#surfer), la rompes
quitando el valor por defecto (latch), alargas el pulso de la tecla para ver cómo avanza de más, la
abres en la placa con el teclado y escribes tú un semáforo que avanza con el tiempo.

## Páginas

<!-- gen:paginas -->
| # | Página | Qué hay |
|---|--------|---------|
| 00 | [Máquinas de estados](00-maquinas-de-estados.md) | Qué es una FSM, Moore frente a Mealy, del diagrama al VHDL con dos procesos y un tipo enumerado |
| 01 | [Lab — Cerradura con código](01-lab-cerradura.md) | Una cerradura 1-2-3 con teclado en la placa virtual: estados, transiciones y salida de Moore; escribes tú un semáforo |

→ Empieza por **[00 — Máquinas de estados](00-maquinas-de-estados.md)**.
<!-- /gen:paginas -->

## Conclusiones del módulo

### Qué te llevas

| Idea | Dónde se ha visto |
|------|-------------------|
| Una FSM es registro de estado + lógica de siguiente estado + salida | La cerradura, el detector y el semáforo, los tres con el mismo patrón |
| Moore: la salida solo mira el estado y cambia en el flanco | `abierta` sube en el flanco de 55 ns; `pulso` en el de 15 ns |
| El valor por defecto `estado_sig <= estado;` evita el latch | Sin él, la cerradura se olvida de cada tecla y `ghdl --synth` dice `latch infered` |
| Cada evento, un ciclo | Con la tecla 2 ciclos, 1-2-3 no abre; el detector convierte 4 ciclos de botón en 1 de pulso |
| El tiempo se hace con un contador dentro del estado | Semáforo: 5/2/4 ciclos al simular, 90/30/90 en la placa, mismo VHDL |
| El testbench es la especificación | 1-1-2-3 se cambia primero en el testbench y después en el diseño |

### En una frase

> 🔑 Un problema de control se dibuja como diagrama de estados, cada flecha es una rama del `case`, y la
> FSM solo funciona si cada evento que la hace avanzar dura exactamente un ciclo.
