# Buenas prácticas de diseño

[← Página anterior](README.md) · [Siguiente página →](01-lab-modularidad-y-reutilizacion.md)

Un diseño VHDL que pasa su [testbench](../glosario/01-diseno-digital.md#testbench) hoy lo va a leer mañana otra persona (o tú dentro de tres meses), lo
va a reutilizar en otro proyecto y lo va a cambiar sin querer romperlo. Las buenas prácticas son lo que
hace eso posible: cómo se organizan los ficheros, cómo se llaman las cosas, cómo se parte un diseño en
piezas, cómo se documenta y cómo se comprueba que un cambio no ha roto nada. No son estética: cada una
evita un fallo concreto que en este curso ya has visto (un `unit not found`, un [latch](../glosario/03-combinacional.md#latch), un [doble driver](../glosario/02-lenguaje-vhdl.md#doble-driver), un
número que nadie sabe de dónde sale).

## Organización del código

### Un fichero por entidad, con el mismo nombre

| Regla | Ejemplo | Qué evita |
|-------|---------|-----------|
| Cada entidad en su fichero `<entidad>.vhd` | `sumador_completo.vhd` → `entity sumador_completo` | Buscar dónde está una entidad; dos entidades que se pisan al analizar |
| Su testbench al lado, `<entidad>_tb.vhd` | `sumador_completo_tb.vhd` | Piezas sin prueba; no saber qué prueba qué |
| Una arquitectura por entidad (salvo que haya motivo) | `architecture estructural of sumador_completo` | Que `work` use «la última analizada» sin que lo sepas |
| Nombre de la arquitectura que diga cómo está hecha | `rtl` (describe la lógica), `estructural` (hecha de [instancias](../glosario/07-buenas-practicas.md#instancia)), `sim` (testbench) | Leer el árbol de instancias sin abrir ficheros |

### Carpetas

En el curso, cada ejercicio es una carpeta con sus diseños, sus testbenches y su `placa.yaml`. En un proyecto
mayor, lo habitual es separar por función y no por tipo de fichero:

```text
proyecto/
  rtl/            diseños que se sintetizan (una entidad por fichero)
    comun/        piezas reutilizables: base_tiempos.vhd, sincronizador.vhd…
    avisador/     avisador.vhd y lo que solo usa él
  tb/             testbenches (uno por entidad que se prueba)
  scripts/        cómo se simula, se prueba y se sintetiza
```

### Orden de análisis y librería `work`

[GHDL](../glosario/01-diseno-digital.md#ghdl) analiza fichero a fichero y guarda cada unidad en la [librería](../glosario/01-diseno-digital.md#libreria-work) `work` (`build/work-obj08.cf`). Una
instancia `entity work.semisumador` solo funciona si `semisumador` **ya está analizado**: `work` es un
catálogo de lo analizado, no una carpeta donde se busque. Por eso se analiza **de abajo arriba** (lo que no
depende de nadie primero; el testbench al final), o se deja que la herramienta calcule el orden.

Registra todos los ficheros y deja que -m analice en orden lo que necesita el testbench:

```bash
ghdl -i --std=08 --workdir=build *.vhd
```

Analiza lo que haga falta, en orden, y elabora `sumador_tresbits_tb`:

```bash
ghdl -m --std=08 --workdir=build sumador_tresbits_tb
```

Fichas: [`ghdl -a`](../comandos-lab.md#ghdl-a) · [`ghdl -i` + `ghdl -m`](../comandos-lab.md#ghdl-i-m).
El orden equivocado da `unit "sumador_completo" not found in library "work"`
([lab 01](01-lab-modularidad-y-reutilizacion.md)).

### Packages para lo compartido

Cuando varias entidades usan las mismas constantes o tipos (el periodo de [reloj](../glosario/04-secuencial.md#reloj), el ancho de un bus, los
estados de una máquina), se declaran **una vez** en un `package` y cada fichero lo usa con `use work.…`:

```vhdl
-- constantes_pkg.vhd: lo que comparten varias entidades del proyecto
library ieee;
use ieee.std_logic_1164.all;

package constantes_pkg is
  constant FRECUENCIA_HZ : positive := 100_000_000;    -- reloj de la placa
  constant ANCHO_DATO    : positive := 8;
  subtype dato_t is std_logic_vector(ANCHO_DATO - 1 downto 0);
end package constantes_pkg;
```

```vhdl
use work.constantes_pkg.all;     -- en cada fichero que lo necesite
```

El [package](../glosario/07-buenas-practicas.md#package) se analiza **antes** que quien lo usa, como cualquier otra dependencia.

## Nombres

Un nombre tiene que decir qué es la señal **en el circuito**, no cómo se te ocurrió escribirla: `cuenta`,
`aviso`, `acarreo`, no `x1`, `tmp`, `s`. Sufijos habituales:

| Sufijo o forma | Significa | Ejemplo |
|----------------|-----------|---------|
| `_n` | Activa a nivel **bajo** (vale `'0'` cuando está activa) | `rst_n`, `cs_n` |
| `_r` | **Registrada**: sale de un [flip-flop](../glosario/04-secuencial.md#flip-flop-d) | `cuenta_r`, `ciclos_r` |
| `_i`, `_o` | Puerto de entrada, de salida (en equipos que lo usan) | `dato_i`, `listo_o` |
| `_t` | Tipo | `estado_t`, `dato_t` |
| MAYÚSCULAS | Constantes y [generics](../glosario/04-secuencial.md#generic) | `UMBRAL`, `CICLOS_POR_PASO`, `N` |
| minúsculas con `_` | Señales, puertos, entidades, [etiquetas](../glosario/07-buenas-practicas.md#etiqueta) | `sumador_completo`, `por_encima` |

Lo importante no es qué [convenio](../glosario/07-buenas-practicas.md#convenio-de-nombres), sino **uno** y siempre el mismo en todo el proyecto.

### Etiquetas de procesos e instancias

Cada proceso y cada instancia lleva una etiqueta que dice qué hace: `contador: process(clk)`,
`sumador_columna01: entity work.sumador_completo`. Las etiquetas aparecen en el árbol de instancias
(`ghdl -r … --disp-tree=inst`), en los **Scopes** de [Surfer](../surfer.md#anadir-senales), en el Verilog
de la [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) y en los mensajes de error. Sin etiqueta, GHDL inventa un nombre (`P0`, `P1`…) y nadie sabe
cuál es cuál.

## Constantes y generics en lugar de números mágicos

Un número suelto en el código (`if x1 = 49`) es una decisión sin explicar: ¿por qué 49?, ¿qué pasa si
cambio el reloj?, ¿hay otro 49 en otro sitio que tiene que cambiar a la vez?

| Herramienta | Cuándo | Ejemplo |
|-------------|--------|---------|
| `constant` en la arquitectura | Valor fijo que solo usa esa entidad | `constant ULTIMO : natural := CICLOS - 1;` |
| `generic` en la entidad | Valor que decide **quien instancia** | `generic (N : positive := 4)`, `UMBRAL : natural := 15` |
| `constant` en un package | Valor que comparten varias entidades | `FRECUENCIA_HZ` |

```vhdl
-- Antes: ¿qué es 49?
if x1 = 49 then
-- Después: 50 ciclos por paso, y el código lo dice
if ciclos_r = CICLOS_POR_PASO - 1 then
```

Un generic, además, convierte un diseño en una familia: el mismo `sumador_n` vale para 3, 4 o 32 bits, y el
mismo `base_tiempos` para cualquier divisor. En la [placa virtual](../placa-virtual.md#placa-yaml) se usan
para escalar tiempos (`genericos: { CICLOS_US: 1 }`) sin tocar el VHDL.

## Modularidad y reutilización

Un diseño se parte en **entidades** que hacen una sola cosa, y se monta con instancias:

```text
sumador_tresbits            (estructural: 3 instancias)
├── sumador_columna01 : sumador_completo   (estructural: 2 instancias + OR)
│   ├── semisumador_01 : semisumador       (rtl: XOR + AND)
│   └── semisumador_02 : semisumador
├── sumador_columna02 : sumador_completo
└── sumador_columna03 : sumador_completo
```

### `entity work.X` frente a `component`

Hay dos formas de instanciar. En el curso se usa la **instanciación directa**, que es más corta y la
comprueba el compilador contra la entidad real:

```vhdl
-- Instanciación directa (VHDL-93 en adelante): la del curso
semisumador_01: entity work.semisumador
  port map (a => a, b => b, s => s1, cout => c1);
```

```vhdl
-- Con component: se declara la "huella" de la pieza y se instancia por su nombre
architecture estructural of sumador_completo is
  component semisumador is
    port (a, b : in std_logic; s, cout : out std_logic);
  end component;
  signal s1, c1, c2 : std_logic;
begin
  semisumador_01: semisumador
    port map (a => a, b => b, s => s1, cout => c1);
  -- …
```

| | `entity work.X` | `component` |
|---|-----------------|-------------|
| Qué se escribe | Solo la instancia | Declaración del componente + instancia |
| Si la entidad cambia de puertos | Error al analizar | Error al elaborar (más tarde) |
| Cuándo se ve | Código nuevo, un solo proyecto | Código antiguo, librerías de terceros, cajas negras (IP) cuya entidad no tienes |

### Generics y `for … generate`

Cuando un bloque se repite N veces igual, no se copia: un `for … generate` coloca las N copias y un generic
dice cuántas.

```vhdl
columnas: for i in 0 to N-1 generate           -- una columna por bit
  sumador_columna: entity work.sumador_completo
    port map (a => a(i), b => b(i), cin => c(i), s => s(i), cout => c(i+1));
end generate columnas;
```

Reutilizar significa que una pieza **probada** se usa en otro sitio sin cambiarla: `sumador_completo` se
usa tres veces en `sumador_tresbits` y N veces en `sumador_n`, y su testbench viaja con ella. Lo practicas en
el [lab 01](01-lab-modularidad-y-reutilizacion.md).

> [!NOTE]
> La [jerarquía](../glosario/07-buenas-practicas.md#jerarquia) es para las personas. La síntesis la **[aplana](../glosario/07-buenas-practicas.md#aplanado)** al llevarla al chip (`flatten`): el sumador de
> 3 bits acaba siendo 15 celdas sueltas (6 XOR, 6 AND, 3 OR). Que el esquema final no tenga cajas no es un error.

## Documentación

### La cabecera de cada fichero

Arriba de cada diseño, lo que el código no dice:

```vhdl
--------------------------------------------------------------------------------
-- base_tiempos: genera un pulso de habilitación (tick) cada CICLOS ciclos de reloj.
--
-- Qué hace:  cuenta ciclos de clk de 0 a CICLOS-1; en la vuelta pone tick a '1'
--            durante UN ciclo. tick es un ENABLE, no un reloj.
-- Generics:  CICLOS  ciclos de reloj entre dos ticks
-- Puertos:   clk   reloj del sistema
--            rst   reset síncrono, activo a nivel alto
--            tick  '1' un ciclo de cada CICLOS
-- Tiempos:   el primer tick llega CICLOS + 1 flancos después de soltar rst.
-- Se prueba sola con base_tiempos_tb.vhd.
--------------------------------------------------------------------------------
```

| Apartado | Para qué |
|----------|----------|
| Qué hace | Una o dos frases, en el lenguaje del problema |
| Puertos | Qué es cada patilla, unidades, nivel activo |
| Generics | Qué decide cada uno y su valor habitual |
| Supuestos | Lo que tiene que cumplirse (anchos, rangos, frecuencias); si se puede, con un `assert` en el diseño |
| Tiempos | Latencia, cada cuánto cambia, cuánto dura un pulso |
| Necesita / Se prueba con | Dependencias (orden de análisis) y su testbench |

### Comentarios del porqué

El código ya dice **qué** hace; el comentario dice **por qué**: `-- solo avanza con el enable` o
`-- registrado: dura un ciclo exacto`. Un comentario que repite la línea (`-- suma 1`) sobra; uno que
explica una decisión (`-- 49 = 50 ciclos - 1: el contador empieza en 0`) ahorra una tarde.

### El testbench como documentación ejecutable

El testbench dice qué tiene que hacer el diseño, con ejemplos, y **no se queda viejo**: si el diseño cambia y
el testbench no, falla. Comentarios de casos legibles (`--  7 + 1 + 0 =  8   (1) 000`) y mensajes con
esperado y obtenido (`se esperaba 0100 pero el circuito da 0010`) lo convierten en la mejor documentación
del bloque.

## Estrategias de mantenimiento

### El testbench como regresión

Una **[regresión](../glosario/07-buenas-practicas.md#regresion)** es volver a pasar todas las pruebas después de un cambio para ver que lo que funcionaba
sigue funcionando. En el curso, cada ejercicio tiene su testbench y `scripts/probar-curso.sh` los pasa
todos.

Todos los ejercicios del curso (o: make test).

```bash
scripts/probar-curso.sh
```

Solo los de un módulo:

```bash
scripts/probar-curso.sh M07
```

```text
OK     dado         ejercicios/M07-01-modularidad-y-reutilizacion
OK     dado         ejercicios/M07-02-revisar-y-mejorar
OK     solucion     ejercicios/M07-02-revisar-y-mejorar
OK     esqueleto    construye/M07-01-modularidad-y-reutilizacion (falla, como debe)
OK     solucion     construye/M07-01-modularidad-y-reutilizacion
```

Ficha: [`scripts/probar-curso.sh` y `make test`](../comandos-lab.md#probar-curso-sh). La regla es lanzarla
**antes** de un cambio (para saber que partes de verde) y **después** (para saber que sigues en verde). Si
algo se rompe, el último cambio es el culpable, y por eso los cambios son pequeños.

### Control de versiones con commits pequeños

Un commit por cambio con sentido («quita el latch de tmp», «renombra puertos»), cada uno con la regresión
en verde. Si algo falla, se deshace un paso y no una semana. En el curso, tu fork guarda tus cambios así.

### Un estilo común

Mayúsculas, sangrías, alineación de `port map`, orden de las secciones… lo que sea, pero igual en todo el
proyecto. Hay herramientas que lo comprueban solas, como **VSG** (VHDL Style Guide, `vsg`), que revisa un
fichero contra unas reglas y puede corregirlo. En el curso no se usa; en un equipo, ahorra discusiones en
la revisión.

### Revisión de código con una lista de comprobación

Antes de aceptar un cambio, otra persona lo lee con una lista. La de abajo es la del
[lab 02](02-lab-revisar-y-mejorar.md).

<a id="lista-de-comprobacion"></a>
## Lista de comprobación de revisión hardware

| Punto | Qué buscar | Cómo se detecta | Arreglo |
|-------|-----------|-----------------|---------|
| **Latch** | [Proceso combinacional](../glosario/03-combinacional.md#proceso-combinacional) con un `if` sin `else` o un `case` sin `others` que no asigna en todas las ramas | `ghdl --synth`: `latch infered for net "…"` | Asignar en todas las ramas, o `when … else` concurrente |
| **Doble driver** | La misma señal escrita en dos procesos, o en un proceso y en una [asignación concurrente](../glosario/02-lenguaje-vhdl.md#asignacion-concurrente) | `ghdl --synth`: `multiple assignments for "…"`; en simulación, `X` cuando los dos discrepan | Una señal, un solo sitio que la escribe |
| **[Reloj derivado](../glosario/04-secuencial.md#reloj-derivado)** | `rising_edge(tick)` o un reloj hecho con lógica | Leer: más de una señal en `rising_edge(…)` | Un solo reloj; los tiempos con [enables](../glosario/04-secuencial.md#enable) (`if tick = '1'`) |
| **[Lista de sensibilidad](../glosario/03-combinacional.md#lista-de-sensibilidad)** | Proceso combinacional que lee señales que no están en su lista | El testbench falla donde la síntesis no dice nada | `process(all)` ([VHDL-2008](../glosario/02-lenguaje-vhdl.md#vhdl-2008)) o asignación concurrente |
| **Reset** | [Registros](../glosario/04-secuencial.md#registro) sin valor de reset; resets mezclados (síncrono y asíncrono) | Leer; `U` en las ondas después del reset | Todos los registros con reset, del mismo tipo |
| **[Números mágicos](../glosario/07-buenas-practicas.md#numero-magico)** | `49`, `20000`, `15` sueltos | Leer | `constant` o `generic` con nombre y comentario |
| **Nombres** | `x1`, `tmp`, `s`, `a`; sufijos que no cumplen el convenio | Leer | Nombre de lo que es en el circuito; `_n`, `_r` |
| **Anchos** | Vectores que no casan, `cin` de 3 bits, una cuenta que no cabe | `ghdl -a` (anchos distintos); un `assert` de supuesto | Declarar cada puerto con su ancho; comprobar supuestos con `assert` |
| **Estructura y documentación** | Varias funciones en un proceso; sin [cabecera](../glosario/07-buenas-practicas.md#cabecera); sin etiquetas | Leer | Una función por entidad, con cabecera y su testbench |

## Asistentes de código mientras aprendes

El Codespace del curso no trae Copilot, y la recomendación es **no usarlo mientras aprendes VHDL**. El motivo
es real: al escribir los puertos de un sumador, Copilot sugirió

```vhdl
    a, b, cin : in std_logic_vector(2 downto 0);   -- sugerencia: cin sale de 3 bits
```

Lo declarado con comas comparte tipo, así que `cin` quedó como un vector de 3 bits. El código analizaba, y
el error solo apareció al conectar el testbench. Un asistente escribe código **plausible**, no código que
cumpla tu especificación; para darte cuenta de que `cin` debería ser un `std_logic` hay que saberlo antes.
Cuando ya sabes leer y revisar VHDL (lo que hace este módulo), un asistente acelera; antes, esconde
justo lo que estás aprendiendo.

```vhdl
    a, b : in std_logic_vector(2 downto 0);   -- dos números de 3 bits
    cin  : in std_logic;                      -- el acarreo, aparte: un solo bit
```
