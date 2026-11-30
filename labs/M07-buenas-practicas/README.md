# M07 — Buenas prácticas de diseño

[← Página anterior](../M06-simulacion-y-validacion/03-lab-testbench-de-un-diseno-ajeno.md) · [Siguiente página →](00-buenas-practicas.md)

Hasta aquí has escrito diseños que funcionan. Este módulo trata de que **sigan funcionando** cuando
crecen, cuando otra persona los lee y cuando alguien los cambia: organizar un diseño en componentes
reutilizables y documentados, y revisar y mejorar un diseño existente sin romper su [testbench](../glosario/01-diseno-digital.md#testbench).

## Qué aprenderás

- Partir un circuito en entidades que se instancian unas a otras, analizarlas en el orden correcto y
  depurarlas bajando por la [jerarquía](../glosario/07-buenas-practicas.md#jerarquia).
- Escribir un bloque una vez y reutilizarlo con distintos tamaños gracias a un `generic` y un `for … generate`.
- Revisar un diseño heredado con una [lista de comprobación](../glosario/07-buenas-practicas.md#revision-de-codigo) y con `ghdl --synth`, y encontrar el caso que su
  testbench no prueba.
- Mejorarlo en pasos pequeños (un solo [driver](../glosario/02-lenguaje-vhdl.md#doble-driver), sin [latch](../glosario/03-combinacional.md#latch), nombres, [generics](../glosario/04-secuencial.md#generic), dos entidades, [cabecera](../glosario/07-buenas-practicas.md#cabecera)) con la
  [regresión](../glosario/07-buenas-practicas.md#regresion) en verde después de cada uno.

## Teoría

Las reglas, con sus porqués, están en [00 — Buenas prácticas de diseño](00-buenas-practicas.md): un fichero
por entidad, nombres y sufijos, generics en lugar de [números mágicos](../glosario/07-buenas-practicas.md#numero-magico), cabeceras, el testbench como regresión
y la [lista de comprobación de revisión](00-buenas-practicas.md#lista-de-comprobacion).

| Práctica | Qué evita | Dónde se ve |
|----------|-----------|-------------|
| Un fichero por entidad, analizado de abajo arriba | `unit "…" not found in library "work"` | Lab 01 |
| Cada pieza con su testbench | No saber qué nivel de la jerarquía falla | Lab 01 |
| Generics y `for … generate` | Copiar [instancias](../glosario/07-buenas-practicas.md#instancia) a mano y equivocarse de índice | Lab 01 (Constrúyelo tú) |
| Asignar en todas las ramas | Latch involuntario | Lab 02 |
| Una señal, un solo driver | `X` en el caso que nadie probó | Lab 02 |
| Nombres, generics, cabecera | Código que nadie se atreve a tocar | Lab 02 |
| Regresión en cada cambio | Romper sin enterarse | Labs 01 y 02 |

> [!NOTE]
> Una buena práctica no hace que el diseño funcione: hace que se note enseguida cuando deja de funcionar.

### Bloque 1 — Jerarquía de componentes

Un diseño grande se monta con instancias: cada `etiqueta: entity work.pieza port map (…)` coloca una copia
de otra entidad. [GHDL](../glosario/01-diseno-digital.md#ghdl), al elaborar, construye el **árbol de instancias** a partir del testbench. La demo lo
enseña con el diseño más pequeño del curso, la puerta AND de M01.

**Qué se demuestra:** que el circuito que se simula es un árbol de instancias, y cómo se ve. Lo que pasa
cuando el árbol tiene varios niveles se deja para el lab.

**Paso 1 — El árbol de un diseño de un nivel.** Se analiza, se elabora y se simula la puerta AND pidiendo a
GHDL que muestre la jerarquía.

Desde la raíz del repositorio, la carpeta del ejercicio de M01:

```bash
cd ejercicios/M01-01-simular-sin-placa
mkdir -p build
```

Desde la raíz del repositorio, analiza `puerta_and.vhd` y `puerta_and_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build puerta_and.vhd puerta_and_tb.vhd
```

Elabora `puerta_and_tb`:

```bash
ghdl -e --std=08 --workdir=build puerta_and_tb
```

`--disp-tree=inst`: muestra el árbol de instancias antes de simular.

```bash
ghdl -r --std=08 --workdir=build puerta_and_tb --disp-tree=inst --assert-level=error
```

Fichas: [`ghdl -a`](../comandos-lab.md#ghdl-a), [`ghdl -e`](../comandos-lab.md#ghdl-e), [`ghdl -r`](../comandos-lab.md#ghdl-r).

**Resultado:**

```text
puerta_and_tb [entity]
`-sim [arch]
  `-dut [instance]
    `-puerta_and [entity]
      `-rtl [arch]
std.standard [package]
std.textio [package]
ieee.std_logic_1164 [package]
std.env [package]
puerta_and_tb.vhd:38:5:@50ns:(report note): puerta_and: 4 casos OK
simulation finished @50ns
```

**Cómo se lee:**

| Línea | Qué es |
|-------|--------|
| `puerta_and_tb [entity]` / `sim [arch]` | La raíz: el testbench y su arquitectura |
| `dut [instance]` | La [etiqueta](../glosario/07-buenas-practicas.md#etiqueta) de la instancia que hace el testbench |
| `puerta_and [entity]` / `rtl [arch]` | Lo que se colocó ahí: la entidad y la arquitectura usada |
| `[package]` | Las librerías que usa el diseño |

**Qué señalar en pantalla:** el árbol tiene un solo nivel bajo `dut`, porque `puerta_and` no instancia nada.
Las etiquetas (`dut`) son las mismas que aparecen en **Scopes** de [Surfer](../surfer.md#anadir-senales).

La pregunta que abre el lab: **si `puerta_and` instanciara otras entidades, y esas otras, ¿en qué orden habría
que analizar los ficheros, cómo se encontraría un fallo en la pieza de abajo y qué quedaría de esa jerarquía
en el circuito sintetizado?**

→ **Ahora tú: M07-01** — [Lab — Modularidad y reutilización](01-lab-modularidad-y-reutilizacion.md): un
sumador de 3 bits de tres niveles, su orden de análisis, su árbol, su esquema [aplanado](../glosario/07-buenas-practicas.md#aplanado) y tu propio sumador
de N bits con `generic` y `for … generate`.

### Bloque 2 — Revisar con herramientas

Un testbench que pasa solo dice que pasan sus casos. La [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) mira el diseño de otra forma: tiene que
convertirlo en un circuito y protesta si lo que describes no es lo que crees. La demo lo enseña con un
proceso de cuatro líneas.

**Qué se demuestra:** que `ghdl --synth` detecta un latch que la simulación no enseña. Revisar un diseño
completo, con varios problemas a la vez, se deja para el lab.

**Paso 1 — Un proceso con una rama sin asignar.** Se escribe en una carpeta temporal un selector que copia
`a` en `y` cuando `sel = '1'`… y no dice qué pasa cuando `sel = '0'`.

Crea una carpeta temporal fuera del repositorio y entra en ella:

```bash
mkdir -p /tmp/demo-latch && cd /tmp/demo-latch
```

Crea el fichero `elige.vhd`:

```bash
code elige.vhd
```

Pega el selector y guarda:

```vhdl
library ieee;
use ieee.std_logic_1164.all;

entity elige is
  port (
    sel  : in  std_logic;
    a    : in  std_logic;
    y    : out std_logic
  );
end entity elige;

architecture rtl of elige is
begin
  process(sel, a)
  begin
    if sel = '1' then
      y <= a;            -- y si sel = '0'... ¿qué vale y?
    end if;
  end process;
end architecture rtl;
```

**Paso 2 — Preguntar a la síntesis.**

Crea la carpeta de trabajo `build/`:

```bash
mkdir -p build
```

Analiza `elige.vhd`:

```bash
ghdl -a --std=08 --workdir=build elige.vhd
```

Sintetiza `elige` a Verilog:

```bash
ghdl --synth --std=08 --workdir=build --out=verilog elige > build/elige.v
echo $?
```

Ficha: [`ghdl --synth` + Yosys](../comandos-lab.md#ghdl-synth).

**Resultado:**

```text
elige.vhd:14:3:error: latch infered for net "y" (use --latches)
  process(sel, a)
  ^
1
```

**Cómo se lee:** con `sel = '0'` el proceso no asigna `y`, así que `y` tiene que **recordar** su valor
anterior; para eso hace falta una memoria sin [reloj](../glosario/04-secuencial.md#reloj), un **latch**. Un testbench que solo probara `sel = '1'`
pasaría sin enterarse.

**Qué señalar en pantalla:** el mensaje apunta al proceso (línea 14), no a la línea del `if`: el problema
no es una línea, es una rama que falta.

La pregunta que abre el lab: **si te heredan un diseño que pasa su testbench pero tiene esto, un doble driver
y nombres que no dicen nada, ¿cómo lo encuentras todo y cómo lo arreglas sin romper lo que ya funcionaba?**

→ **Ahora tú: M07-02** — [Lab — Revisar y mejorar un diseño](02-lab-revisar-y-mejorar.md): un avisador
heredado que revisas con la lista de comprobación y con la síntesis, al que añades el caso que faltaba y que
mejoras en seis pasos con la regresión en verde.

## Páginas

<!-- gen:paginas -->
| # | Página | Qué hay |
|---|--------|---------|
| 00 | [Buenas prácticas de diseño](00-buenas-practicas.md) | Un fichero por entidad, nombres, constantes y generics, cabeceras, testbench como regresión y make test |
| 01 | [Lab — Modularidad y reutilización](01-lab-modularidad-y-reutilizacion.md) | Un sumador de 3 bits hecho con tres sumadores completos (jerarquía y aplanado en el esquema); escribes tú un sumador de N bits con generic y for…generate |
| 02 | [Lab — Revisar y mejorar un diseño](02-lab-revisar-y-mejorar.md) | Revisas un diseño que funciona a medias: latch, doble driver, números mágicos y [nombres opacos](../glosario/07-buenas-practicas.md#convenio-de-nombres); lo mejoras sin que su testbench deje de pasar |

→ Empieza por **[00 — Buenas prácticas de diseño](00-buenas-practicas.md)**.
<!-- /gen:paginas -->

## Conclusiones del módulo

### Qué has visto

Un diseño mantenible es un árbol de entidades pequeñas, cada una en su fichero, con su cabecera y su
testbench; los tamaños y los tiempos son generics con nombre, y cada señal se escribe en un solo sitio.
Mantenerlo es cambiarlo en pasos pequeños con la regresión en verde después de cada uno.

### Lo que se rompe y cómo se ve

| Fallo | Señal | Herramienta |
|-------|-------|-------------|
| Orden de análisis | `unit "…" not found in library "work"` | `ghdl -a`; lo resuelve `ghdl -i` + `ghdl -m` |
| Pieza de abajo rota | Fallan su testbench y todos los de arriba | Un testbench por pieza |
| Latch | `latch infered for net "…"` | `ghdl --synth` |
| Doble driver | `multiple assignments`; `X` en el caso no probado | `ghdl --synth` y un caso nuevo en el testbench |
| [Lista de sensibilidad](../glosario/03-combinacional.md#lista-de-sensibilidad) incompleta | El testbench falla; la síntesis calla | El testbench ampliado |
| Puertos renombrados | `no declaration for "…"` en el `port map` | `ghdl -a` del testbench |

### Cómo se trabaja

1. Antes de tocar nada: la regresión en verde (`scripts/probar-curso.sh`, `make test`).
2. Revisar con la lista de comprobación y con `ghdl --synth`.
3. Cada fallo encontrado, primero como caso del testbench (rojo) y después arreglado (verde).
4. Ordenar con el testbench en verde: nombres, generics, modularidad, cabecera. Un cambio, una regresión, un commit.

> 🔑 El testbench es la especificación y la red de seguridad: con él en verde, un diseño se puede reorganizar entero sin miedo.
