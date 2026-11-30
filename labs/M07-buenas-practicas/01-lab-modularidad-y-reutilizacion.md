# Lab — Modularidad y reutilización

[← Página anterior](00-buenas-practicas.md) · [Siguiente página →](02-lab-revisar-y-mejorar.md)

En este lab practicas la **[jerarquía](../glosario/07-buenas-practicas.md#jerarquia) de componentes**: un diseño hecho de piezas que se instancian unas
dentro de otras. El ejercicio es un sumador de 3 bits construido con tres sumadores completos, cada uno
hecho con dos semisumadores (`ejercicios/M07-01-modularidad-y-reutilizacion/`). Verás en qué orden se
analizan las piezas, cómo se navega la jerarquía en las ondas, qué hace la [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) con ella y cómo
cada pieza se prueba sola. Al final escribes tú un sumador de **N** bits que reutiliza el sumador completo
con un `generic` y un `for … generate`.

### Objetivo

Comprender qué es la jerarquía de componentes y la reutilización ([instancias](../glosario/07-buenas-practicas.md#instancia), [generics](../glosario/04-secuencial.md#generic), generate): cómo
funciona, cómo debe ser, cómo se detectan sus debilidades y cómo se mejora.

### Punto de partida

- Codespace del curso abierto (o el entorno del curso con `scripts/comprobar-entorno.sh` en `Entorno listo`).
- Ejercicio: `ejercicios/M07-01-modularidad-y-reutilizacion/`, con tres diseños y sus tres [testbenches](../glosario/01-diseno-digital.md#testbench):

| Fichero | Qué es |
|---------|--------|
| `semisumador.vhd` / `semisumador_tb.vhd` | La pieza de abajo: suma dos bits |
| `sumador_completo.vhd` / `sumador_completo_tb.vhd` | Dos semisumadores y una OR: suma dos bits y un acarreo |
| `sumador_tresbits.vhd` / `sumador_tresbits_tb.vhd` | Tres sumadores completos en cadena (ripple carry) |
| `placa.yaml` | La [placa virtual](../glosario/01-diseno-digital.md#placa-virtual) del sumador de 3 bits |

- Si has tocado ficheros de la carpeta, vuelve al estado de partida:

```bash
# Deja la carpeta del ejercicio como en el repositorio
git checkout -- ejercicios/M07-01-modularidad-y-reutilizacion
```

```bash
# Entra en la carpeta del ejercicio
cd ejercicios/M07-01-modularidad-y-reutilizacion
```

### Qué está pasando

Un chip de verdad no se dibuja puerta a puerta: se monta con **bloques** que ya funcionan. Un sumador
de 32 bits de un procesador son 32 copias del mismo sumador completo, y cada sumador completo son las
mismas puertas. En VHDL, cada bloque es una **entidad** en su fichero, y quien la usa la **instancia**
(`etiqueta: entity work.pieza port map (…)`): coloca una copia y conecta sus patillas con cables.

```mermaid
flowchart TD
  TB["sumador_tresbits_tb<br/>(testbench)"] -->|dut| S3["sumador_tresbits"]
  S3 -->|sumador_columna01| C1["sumador_completo"]
  S3 -->|sumador_columna02| C2["sumador_completo"]
  S3 -->|sumador_columna03| C3["sumador_completo"]
  C1 -->|semisumador_01| H1["semisumador"]
  C1 -->|semisumador_02| H2["semisumador"]
```

(Cada `sumador_completo` tiene dentro sus dos `semisumador`; en el dibujo solo se ven los de la columna 1.)

| En un proyecto real | En este laboratorio |
|---------------------|---------------------|
| Una [librería](../glosario/01-diseno-digital.md#libreria-work) de bloques probados (sumadores, [contadores](../glosario/04-secuencial.md#contador), UART…) | `semisumador`, `sumador_completo` |
| El bloque que los usa | `sumador_tresbits`, que instancia tres sumadores completos |
| Cada bloque con su banco de pruebas | Un `*_tb.vhd` por pieza |
| El sintetizador que convierte el diseño en el chip | `ghdl --synth` + [Yosys](../glosario/01-diseno-digital.md#yosys) |

### 1 — Leer el testbench como especificación

Antes de mirar cómo está hecho, mira qué tiene que hacer. Abre en el editor
[`sumador_tresbits_tb.vhd`](../../ejercicios/M07-01-modularidad-y-reutilizacion/sumador_tresbits_tb.vhd).
Tiene dos fases: casos escritos a mano, agrupados por lo que comprueban, y un barrido de las 128
combinaciones contra un [modelo de referencia](../glosario/06-simulacion.md#modelo-de-referencia) (`esperado := va + vb + vc`).

```vhdl
    -- Propagación: el acarreo recorre las tres columnas
    probar("111", "001", '0',  '1', "000");  --  7 + 1 + 0 =  8   (1) 000
    probar("111", "000", '1',  '1', "000");  --  7 + 0 + 1 =  8   (1) 000
```

El testbench no sabe nada de semisumadores: solo prueba las patillas de `sumador_tresbits`. Por eso
puedes cambiar cómo está hecho por dentro y el mismo testbench te dice si sigue sumando bien.

### 2 — Leer la jerarquía de abajo arriba

Abre los tres diseños en este orden:
[`semisumador.vhd`](../../ejercicios/M07-01-modularidad-y-reutilizacion/semisumador.vhd),
[`sumador_completo.vhd`](../../ejercicios/M07-01-modularidad-y-reutilizacion/sumador_completo.vhd) y
[`sumador_tresbits.vhd`](../../ejercicios/M07-01-modularidad-y-reutilizacion/sumador_tresbits.vhd).
El semisumador no instancia nada; el sumador completo instancia dos semisumadores:

```vhdl
  semisumador_01: entity work.semisumador       -- a + b
    port map (a => a, b => b, s => s1, cout => c1);

  semisumador_02: entity work.semisumador       -- (a + b) + cin
    port map (a => s1, b => cin, s => s, cout => c2);

  cout <= c1 or c2;                             -- acarreo de cualquiera de los dos
```

| Parte | Qué es |
|-------|--------|
| `semisumador_01:` | La **[etiqueta](../glosario/07-buenas-practicas.md#etiqueta)** de la instancia: el nombre de esta copia. Dos copias de la misma entidad necesitan dos etiquetas |
| `entity work.semisumador` | Qué se coloca: la entidad `semisumador` de la librería `work` |
| `port map (a => a, …)` | Cómo se conecta: `patilla de la pieza => cable de aquí` |
| `s1, c1, c2` | [Cables internos](../glosario/02-lenguaje-vhdl.md#senal-interna) entre las dos copias (señales de la arquitectura) |

`sumador_tresbits` hace lo mismo un nivel más arriba: tres copias de `sumador_completo`
(`sumador_columna01`…`03`), y el acarreo de cada columna (`c1`, `c2`) entra en la siguiente.

### 3 — Analizar en el orden correcto y simular

Analizas los ficheros **de abajo arriba**: primero el que no depende de nadie, al final el testbench.
Cada `entity work.X` busca `X` en la librería `work`, y solo está ahí si se analizó antes.

GHDL no crea la carpeta de trabajo:

```bash
mkdir -p build
```

Analiza de abajo arriba: semisumador -> sumador_completo -> sumador_tresbits -> testbench.

```bash
ghdl -a --std=08 --workdir=build semisumador.vhd sumador_completo.vhd sumador_tresbits.vhd sumador_tresbits_tb.vhd
```

Elabora el testbench (se le pasa la entidad, no el fichero):

```bash
ghdl -e --std=08 --workdir=build sumador_tresbits_tb
```

Simula: para con error si un assert falla y graba las ondas.

```bash
ghdl -r --std=08 --workdir=build sumador_tresbits_tb --assert-level=error --wave=build/wave.ghw
echo $?   # 0 = todo bien
```

Fichas: [`ghdl -a`](../comandos-lab.md#ghdl-a), [`ghdl -e`](../comandos-lab.md#ghdl-e), [`ghdl -r`](../comandos-lab.md#ghdl-r).

**Resultado esperado:**

```text
sumador_tresbits_tb.vhd:82:5:@150ns:(report note): fase 1: 15 casos dirigidos OK
sumador_tresbits_tb.vhd:107:5:@1430ns:(report note): fase 2: 128 casos OK
sumador_tresbits_tb.vhd:110:5:@1440ns:(report note): sumador_tresbits: 143 casos OK
simulation finished @1440ns
0
```

Los 15 [casos dirigidos](../glosario/06-simulacion.md#caso-dirigido) acaban a los 150 ns (15 × 10 ns); el barrido, 128 casos más tarde. Código 0: el
diseño cumple la especificación.

### 4 — Romper: analizar en otro orden

Es la trampa más habitual en cuanto un diseño tiene más de un fichero: analizar «el de arriba» primero.
Borra la librería y analiza en el orden contrario.

Empieza con la librería vacía:

```bash
rm -rf build && mkdir -p build
```

Orden equivocado: primero el que instancia, después lo instanciado.

```bash
ghdl -a --std=08 --workdir=build sumador_tresbits.vhd sumador_completo.vhd semisumador.vhd
echo $?
```

**Resultado esperado:**

```text
sumador_tresbits.vhd:21:34:error: unit "sumador_completo" not found in library "work"
  sumador_columna01: entity work.sumador_completo     -- columna 0 (bit de menos peso)
                                 ^
sumador_tresbits.vhd:24:34:error: unit "sumador_completo" not found in library "work"
  sumador_columna02: entity work.sumador_completo     -- columna 1
                                 ^
sumador_tresbits.vhd:27:34:error: unit "sumador_completo" not found in library "work"
  sumador_columna03: entity work.sumador_completo     -- columna 2 (bit de más peso)
                                 ^
1
```

Un error por instancia, y [GHDL](../glosario/01-diseno-digital.md#ghdl) para en el primer fichero que falla: ni siquiera llega a los otros dos.
Si analizas solo `sumador_completo.vhd` con la librería vacía, el mensaje es el mismo un nivel más abajo:
`unit "semisumador" not found in library "work"`. `work` no es una carpeta donde GHDL busque ficheros:
es un catálogo de lo **ya analizado**. Por eso la [cabecera](../glosario/07-buenas-practicas.md#cabecera) de cada diseño dice qué necesita antes.

### 5 — Dejar que GHDL busque el orden: `-i` y `-m`

Con tres ficheros el orden se recuerda; con treinta, no. `ghdl -i` registra todos los ficheros sin
analizarlos y `ghdl -m` mira qué necesita el testbench y lo analiza en el orden correcto.

Empieza con la librería vacía:

```bash
rm -rf build && mkdir -p build
```

Registra todos los .vhd de la carpeta, en cualquier orden (no analiza):

```bash
ghdl -i --std=08 --workdir=build *.vhd
```

Analiza lo que necesita sumador_tresbits_tb, en orden, y lo elabora:

```bash
ghdl -m --std=08 --workdir=build sumador_tresbits_tb
echo $?
```

Simula igual que antes:

```bash
ghdl -r --std=08 --workdir=build sumador_tresbits_tb --assert-level=error --wave=build/wave.ghw
```

Ficha: [`ghdl -i` + `ghdl -m`](../comandos-lab.md#ghdl-i-m).

**Resultado esperado:**

```text
0
sumador_tresbits_tb.vhd:82:5:@150ns:(report note): fase 1: 15 casos dirigidos OK
sumador_tresbits_tb.vhd:107:5:@1430ns:(report note): fase 2: 128 casos OK
sumador_tresbits_tb.vhd:110:5:@1440ns:(report note): sumador_tresbits: 143 casos OK
simulation finished @1440ns
```

`*.vhd` llega en orden alfabético y da igual: `-m` sigue las dependencias (`entity work.…`) y no el orden
de la línea. Es lo que hace por dentro [`scripts/sim.sh`](../comandos-lab.md#sim-sh).

### 6 — Ver el árbol de instancias

GHDL puede enseñarte la jerarquía que ha montado al elaborar. Es la forma de comprobar que cada etiqueta
está donde crees.

```bash
# Simula 1 ns solo para ver el árbol de instancias
ghdl -r --std=08 --workdir=build sumador_tresbits_tb --disp-tree=inst --stop-time=1ns
```

**Resultado esperado** (el principio del árbol):

```text
sumador_tresbits_tb [entity]
`-sim [arch]
  `-dut [instance]
    `-sumador_tresbits [entity]
      `-estructural [arch]
        +-sumador_columna01 [instance]
        | `-sumador_completo [entity]
        |   `-estructural [arch]
        |     +-semisumador_01 [instance]
        |     | `-semisumador [entity]
        |     |   `-rtl [arch]
        |     `-semisumador_02 [instance]
        |       `-semisumador [entity]
        |         `-rtl [arch]
        +-sumador_columna02 [instance]
        | `-sumador_completo [entity]
```

Cada `[instance]` es una etiqueta; debajo, la entidad que se colocó y la arquitectura que se usó
(`estructural` si está hecha de instancias, `rtl` si describe la lógica directamente). Hay **seis**
semisumadores en el circuito, aunque solo exista un `semisumador.vhd`: eso es reutilizar.

### 7 — Navegar la jerarquía en Surfer

Las ondas guardan todas las señales de todas las instancias. Abre `build/wave.ghw` con [Surfer](../glosario/01-diseno-digital.md#surfer)
([cómo abrirlo](../surfer.md#abrir)).

1. En **Scopes**, despliega `sumador_tresbits_tb` → `dut` → `sumador_columna01` → `semisumador_02`.
2. En **Variables**, añade `a`, `b`, `s` y `cout` de `semisumador_02` ([añadir señales](../surfer.md#anadir-senales)).
3. Sube a `sumador_columna01` y añade también `a`, `b`, `cin`, `s` y `cout`.
4. Pon el cursor entre 40 ns y 50 ns ([cursor](../surfer.md#cursores)): es el caso `2 + 1 + 1`
   (`a=010`, `b=001`, `cin=1`).

En la columna 0 entran `a=0`, `b=1` y `cin=1`. El primer semisumador da `s1=1`; el segundo,
`semisumador_02`, suma ese `1` con `cin=1`: su `s` es `0` y su `cout` es `1`. Es el acarreo que sale de la
columna 0 hacia la 1. Así se depura un diseño jerárquico: bajas por el árbol hasta la pieza donde el
valor deja de ser el que esperas.

### 8 — Probar cada pieza sola

Cada pieza trae su testbench. Si el sumador de 3 bits fallara, lo primero es saber **qué nivel** falla.

El testbench de cada pieza, con la misma librería (ya están registradas con -i):

```bash
ghdl -m --std=08 --workdir=build semisumador_tb
```

Simula:

```bash
ghdl -r --std=08 --workdir=build semisumador_tb --assert-level=error
echo $?
```

Analiza lo que haga falta, en orden, y elabora `sumador_completo_tb`:

```bash
ghdl -m --std=08 --workdir=build sumador_completo_tb
```

Simula:

```bash
ghdl -r --std=08 --workdir=build sumador_completo_tb --assert-level=error
echo $?
```

**Resultado esperado:**

```text
semisumador_tb.vhd:38:5:@50ns:(report note): semisumador: 4 casos OK
simulation finished @50ns
0
sumador_completo_tb.vhd:43:5:@90ns:(report note): sumador_completo: 8 casos OK
simulation finished @90ns
0
```

Una pieza que tiene su testbench se puede reutilizar con confianza: alguien la probó entera (4 y 8
casos) y la prueba viaja con ella.

### 9 — El esquema: cada nivel es una caja

Sintetiza el diseño de más arriba y dibújalo con Yosys.

Netlist en Verilog del sumador de 3 bits (el diseño ya está analizado):

```bash
ghdl --synth --std=08 --workdir=build --out=verilog sumador_tresbits > build/sumador_tresbits.v
```

Esquema de la entidad de arriba: deja `build/sumador_tresbits.svg`.

```bash
yosys -q -p "read_verilog build/sumador_tresbits.v; proc; opt; clean -purge; show -format svg -prefix build/sumador_tresbits sumador_tresbits"
```

Ficha: [`ghdl --synth` + Yosys](../comandos-lab.md#ghdl-synth).

**Resultado esperado:** `build/sumador_tresbits.svg`. Ábrelo en el editor: tiene **tres cajas**,
`sumador_columna01`, `sumador_columna02` y `sumador_columna03`, del tipo `sumador_completo`, unidas por
los acarreos. No hay puertas ni semisumadores: `show` dibuja **un nivel** de la jerarquía.

En el Verilog se ve por qué: GHDL ha escrito un `module` por entidad y cada instancia como una caja.

```bash
# Las instancias del módulo de arriba
grep -n "sumador_completo sumador_columna" build/sumador_tresbits.v
```

```text
82:  sumador_completo sumador_columna01 (
93:  sumador_completo sumador_columna02 (
104:  sumador_completo sumador_columna03 (
```

### 10 — Aplanar: lo que de verdad va al chip

Un chip no tiene cajas: tiene puertas. Para llevarlo a la FPGA, el sintetizador **[aplana](../glosario/07-buenas-practicas.md#aplanado)** la jerarquía
(`flatten`): sustituye cada caja por lo que tiene dentro. Pide a Yosys las cuentas antes y después.

```bash
# Celdas por módulo, con la jerarquía (sin aplanar)
yosys -p "read_verilog build/sumador_tresbits.v; hierarchy -top sumador_tresbits; proc; opt; clean -purge; stat" | sed -n '/design hierarchy/,/xor/p'
```

**Resultado esperado:**

```text
=== design hierarchy ===

   sumador_tresbits                  1
     sumador_completo                3
       semisumador                   2

   Number of wires:                 58
   Number of wire bits:             64
   Number of public wires:          58
   Number of public wire bits:      64
   Number of memories:               0
   Number of memory bits:            0
   Number of processes:              0
   Number of cells:                 15
     $and                            6
     $or                             3
     $xor                            6
```

```bash
# El mismo circuito aplanado: deja build/sumador_tresbits_plano.svg
yosys -q -p "read_verilog build/sumador_tresbits.v; hierarchy -top sumador_tresbits; flatten; proc; opt; clean -purge; show -format svg -prefix build/sumador_tresbits_plano sumador_tresbits"
```

**Cómo se lee:** 1 sumador de 3 bits → 3 sumadores completos → 2 semisumadores cada uno. En total,
15 celdas: 6 XOR y 6 AND (dos por semisumador, seis semisumadores) y 3 OR (una por sumador completo).
`build/sumador_tresbits_plano.svg` dibuja esas 15 celdas sueltas, sin cajas. **No es un error**: la
jerarquía es para las personas (leer, probar, reutilizar); al chip le da igual.

### 11 — Míralo en la placa

Pasa el testbench → míralo en la placa. Desde la raíz del repositorio.

Vuelve a la raíz del repositorio:

```bash
cd /workspaces/vhdl-diseno-digital-101
```

Monta sumador_tresbits en la placa virtual (puerto 8080):

```bash
scripts/placa.sh ejercicios/M07-01-modularidad-y-reutilizacion
```

Ficha: [`scripts/placa.sh`](../comandos-lab.md#placa-sh) · [la placa virtual](../placa-virtual.md#arrancar).

**Resultado esperado** (última línea):

```text
     0.00ns INFO     cocotb.sumador_tresbits            Placa virtual de 'sumador_tresbits' en http://localhost:8080  (Ctrl+C para parar)
```

Abre la página (pestaña **PUERTOS** (PORTS), puerto 8080, **Abrir en el navegador**). En **ENTRADAS**, pon `a = 6`
(`110`), `b = 3` (`011`) y `cin = 0`. En **SALIDAS**, `cout` se enciende y `s` vale `1` (`001`): la palabra
`cout&s` del **Osciloscopio** es `1001`, 9. Abajo, **Esquema sintetizado (Yosys)** enseña las mismas tres
cajas del paso 9. Para la placa con `Ctrl+C`. La placa enseña; los 143 casos del testbench garantizan.

## Comprueba tu entendimiento

**El orden de análisis**
Con la librería vacía (`rm -rf build && mkdir -p build`), analiza solo `sumador_completo.vhd` con `ghdl -a`.
→ `unit "semisumador" not found in library "work"` dos veces (una por instancia) y código 1.

**La etiqueta es el nombre de la copia**
Lee el árbol del paso 6 y busca cuántas veces aparece `semisumador_01 [instance]`.
→ Tres: una dentro de cada `sumador_columna0N`. La misma etiqueta puede repetirse en distintos niveles,
nunca dos veces en la misma arquitectura.

**Qué ve la síntesis**
Sintetiza `sumador_completo` en vez de `sumador_tresbits` (`ghdl --synth … sumador_completo`) y dibújalo.
→ Dos cajas `semisumador` (`semisumador_01` y `semisumador_02`) y una OR.

## Investiga

El catálogo `build/work-obj08.cf` es texto: guarda qué entidades y arquitecturas hay en `work`. Ábrelo en
el editor después del paso 5 y busca las líneas `entity` y `architecture`: verás `semisumador`,
`sumador_completo` y `sumador_tresbits` con sus arquitecturas (`rtl`, `estructural`). Después compáralo
con lo que dice GHDL:

```bash
# Unidades analizadas en la librería work
ghdl --dir --std=08 --workdir=build
```

```text
# Library work
# Directory: build/
entity sumador_tresbits_tb
architecture sim of sumador_tresbits_tb
entity sumador_tresbits
architecture estructural of sumador_tresbits
entity sumador_completo_tb
architecture sim of sumador_completo_tb
entity sumador_completo
architecture estructural of sumador_completo
entity semisumador_tb
architecture sim of semisumador_tb
entity semisumador
architecture rtl of semisumador
```

¿Qué arquitectura de `sumador_completo` usa `sumador_tresbits`? Con una sola arquitectura por entidad,
la única que hay; si hubiera dos, la **última analizada**. Por eso un fichero por entidad, con una sola
arquitectura, evita sorpresas.

## Experimenta

Predice antes de ejecutar: si cambias `or` por `and` en el acarreo del sumador completo
(`cout <= c1 and c2;`), ¿qué testbenches fallan?

Con el cambio guardado en `sumador_completo.vhd`, registra los ficheros:

```bash
ghdl -i --std=08 --workdir=build *.vhd
```

Lanza los tres testbenches, de abajo arriba:

```bash
for tb in semisumador_tb sumador_completo_tb sumador_tresbits_tb; do
  echo "== $tb"
  ghdl -m --std=08 --workdir=build $tb > /dev/null && ghdl -r --std=08 --workdir=build $tb --assert-level=error
  echo $?
done
```

**Resultado esperado:**

```text
== semisumador_tb
semisumador_tb.vhd:38:5:@50ns:(report note): semisumador: 4 casos OK
simulation finished @50ns
0
== sumador_completo_tb
sumador_completo_tb.vhd:25:7:@40ns:(assertion error): a=0 b=1 cin=1: se esperaba 10 pero el circuito da 00
ghdl:error: assertion failed
ghdl:error: simulation failed
1
== sumador_tresbits_tb
sumador_tresbits_tb.vhd:37:7:@50ns:(assertion error): a=010 b=001 cin=1: se esperaba 0100 pero el circuito da 0010
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** el semisumador sigue bien; fallan el sumador completo y **todo lo que lo usa**. El
testbench más bajo que falla señala la pieza rota: `0 + 1 + 1` debería dar `10` y da `00` porque los dos
semisumadores nunca dan acarreo a la vez. Deshaz el cambio (`git checkout -- sumador_completo.vhd`).

## Constrúyelo tú: tu propio sumador de N bits

**Qué está pasando:** `sumador_tresbits` repite a mano tres instancias casi iguales. Si mañana hace falta
uno de 8 o de 32 bits, copiar y pegar instancias es la forma segura de equivocarse en un índice. Vas a
escribir `sumador_n`: un sumador del tamaño que diga un **generic** `N`, que reutiliza el mismo
`sumador_completo` con un `for … generate` que coloca una copia por bit. El tamaño lo decide quien lo
instancia (el testbench, con `generic map`), sin tocar tu diseño.

La carpeta [`construye/M07-01-modularidad-y-reutilizacion/`](../../construye/M07-01-modularidad-y-reutilizacion/)
trae copias de `semisumador.vhd` y `sumador_completo.vhd` (las piezas que reutilizas), tu esqueleto
`sumador_n.vhd` y su testbench `sumador_n_tb.vhd`, que prueba las 512 combinaciones de 4 bits.

**Cómo se trabaja en cada paso:**

1. Lees para qué es el paso y qué hace el bloque.
2. Copias el bloque y lo pegas en el fichero, **debajo del comentario de ese paso** (`-- --- PASO N …`), en lugar de la línea `-- (pega aquí el bloque del paso N)`.
3. Guardas y vuelves a simular con los mismos comandos. La salida cambia paso a paso: cada vez fallan menos casos.

### 1 — Abrir el esqueleto y simularlo tal cual

**Para qué:** ver la especificación fallar antes de escribir nada.

**Qué ocurre:** abres [`construye/M07-01-modularidad-y-reutilizacion/sumador_n.vhd`](../../construye/M07-01-modularidad-y-reutilizacion/sumador_n.vhd).
La entidad ya está completa: `generic (N : positive := 4)` y los puertos con `N-1 downto 0`. La
arquitectura tiene los huecos de los pasos 2 a 5. La simulas sin tocar nada.

Desde la raíz del repositorio, entra en la carpeta de tu pieza:

```bash
cd /workspaces/vhdl-diseno-digital-101/construye/M07-01-modularidad-y-reutilizacion
mkdir -p build
```

De abajo arriba: las piezas que reutilizas, tu sumador y el testbench.

```bash
ghdl -a --std=08 --workdir=build semisumador.vhd sumador_completo.vhd sumador_n.vhd sumador_n_tb.vhd
```

Elabora `sumador_n_tb`:

```bash
ghdl -e --std=08 --workdir=build sumador_n_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build sumador_n_tb --assert-level=error --wave=build/wave.ghw
echo $?   # 1 = algún caso falla
```

**Resultado esperado:**

```text
sumador_n_tb.vhd:43:11:@10ns:(assertion error): 0 + 0 + 0: se esperaba s=0000 pero el circuito da s=UUUU
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** el primer caso, `0 + 0 + 0`, ya falla: nadie escribe `s`, así que vale `UUUU`. El
testbench para en el primer error (`--assert-level=error`); los otros 511 casos esperan.

### 2 — La señal de acarreos

**Para qué:** tener un cable por cada acarreo entre columnas, del tamaño que pida `N`.

**Qué ocurre:** declaras un vector de `N+1` acarreos en la zona de declaraciones (antes de `begin`).
`c(i)` es el que **entra** en la columna `i`; `c(N)`, el que sale de la última.

Pega debajo de `-- --- PASO 2`:

```vhdl
  -- c(i) es el acarreo que ENTRA en la columna i; c(N) es el que sale de la última
  signal c : std_logic_vector(N downto 0);
```

**Resultado esperado** (la misma salida):

```text
sumador_n_tb.vhd:43:11:@10ns:(assertion error): 0 + 0 + 0: se esperaba s=0000 pero el circuito da s=UUUU
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** analiza sin errores, pero la salida no cambia: has puesto los cables y aún no los has conectado.
Con `N = 4` son 5 acarreos: `c(0)` (el `cin`), `c(1)`, `c(2)`, `c(3)` entre columnas y `c(4)` (el `cout`).
En `sumador_tresbits` eran `cin`, `c1`, `c2` y `cout`, sueltos.

### 3 — El acarreo de entrada

**Para qué:** que la primera columna reciba el `cin` de fuera, como cualquier otra recibe el de su vecina.

**Qué ocurre:** conectas `cin` al primer acarreo de la cadena, ya en la zona de sentencias (después de `begin`).

Pega debajo de `-- --- PASO 3`:

```vhdl
  c(0) <= cin;                                   -- la columna 0 recibe el cin de fuera
```

**Resultado esperado** (la misma salida):

```text
sumador_n_tb.vhd:43:11:@10ns:(assertion error): 0 + 0 + 0: se esperaba s=0000 pero el circuito da s=UUUU
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** todavía no hay ningún sumador colocado, así que `s` sigue sin escribirse. Con este cable,
todas las columnas serán iguales: cada una lee `c(i)`, también la 0.

### 4 — Una columna por bit con `for … generate`

**Para qué:** colocar `N` copias del sumador completo sin escribirlas a mano.

**Qué ocurre:** un `for … generate` repite la instancia para `i = 0 … N-1`. La columna `i` suma `a(i)`,
`b(i)` y `c(i)`, escribe `s(i)` y deja su acarreo en `c(i+1)`, que es el de entrada de la siguiente.

Pega debajo de `-- --- PASO 4`:

```vhdl
  columnas: for i in 0 to N-1 generate           -- N copias del mismo sumador completo
    sumador_columna: entity work.sumador_completo
      port map (a => a(i), b => b(i), cin => c(i), s => s(i), cout => c(i+1));
  end generate columnas;
```

**Resultado esperado:**

```text
sumador_n_tb.vhd:48:11:@10ns:(assertion error): 0 + 0 + 0: se esperaba cout=0 pero el circuito da cout=U
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** `s` ya es correcta (el `assert` de `s` pasa) y ahora falla el de `cout`: el acarreo está
en `c(N)`, pero nadie lo saca por el puerto. El `generate` necesita su etiqueta (`columnas`); dentro, la
instancia se llama igual en todas las vueltas y GHDL las distingue como `columnas(0)`, `columnas(1)`…

### 5 — El acarreo de salida

**Para qué:** sacar por `cout` el acarreo de la última columna.

**Qué ocurre:** conectas `c(N)` al puerto `cout`.

Pega debajo de `-- --- PASO 5`:

```vhdl
  cout <= c(N);                                  -- el acarreo de la última columna sale fuera
```

**Resultado esperado:**

```text
sumador_n_tb.vhd:59:5:@5130ns:(report note): sumador_n (N=4): 512 casos OK
simulation finished @5130ns
0
```

**Cómo se lee:** las 512 combinaciones de 4 bits suman bien. Tu diseño no dice «4» en ninguna parte: lo
dice el `generic map (N => N)` del testbench. En Surfer, en **Scopes**, verás `dut` → `columnas(0)` …
`columnas(3)`, cada una con su `sumador_columna` y sus dos semisumadores.

### 6 — Decide tú: el tamaño del sumador

**Para qué:** comprobar que el mismo diseño vale para cualquier `N`.

**Qué ocurre:** en `sumador_n_tb.vhd` cambias `constant N : positive := 4;` por `3` y simulas con los
mismos comandos. Antes, predice cuántos casos probará (son `2^N · 2^N · 2`). Después prueba con `5`.

**Resultado esperado** (`N = 3`):

```text
sumador_n_tb.vhd:59:5:@1290ns:(report note): sumador_n (N=3): 128 casos OK
simulation finished @1290ns
0
```

**Resultado esperado** (`N = 5`):

```text
sumador_n_tb.vhd:59:5:@20490ns:(report note): sumador_n (N=5): 2048 casos OK
simulation finished @20490ns
0
```

**Cómo se lee:** con `N = 3` es exactamente el sumador de 3 bits del ejercicio (128 casos); con `N = 5`,
2048 casos y no has tocado `sumador_n.vhd`. Un generic convierte un diseño en una **familia** de diseños.
Vuelve a dejar `N` en `4`.

## Reto

### 1 — El sumador de 3 bits, reutilizando el tuyo

**La situación:** en `ejercicios/M07-01-modularidad-y-reutilizacion/`, `sumador_tresbits` repite tres
instancias a mano. Un compañero propone rehacerlo con tu `sumador_n`, sin tocar el testbench: si los 143
casos siguen pasando, nadie que use `sumador_tresbits` notará el cambio.

**Qué haces:** copia tu `sumador_n.vhd` a la carpeta del ejercicio y cambia la **arquitectura** de
`sumador_tresbits.vhd` (la entidad se queda igual) para que instancie `sumador_n` con 3 bits. Simula con
los comandos del paso 3, añadiendo `sumador_n.vhd` antes de `sumador_tresbits.vhd`.

```bash
# Copia tu sumador de N bits al ejercicio (desde la raíz del repositorio)
cp construye/M07-01-modularidad-y-reutilizacion/sumador_n.vhd ejercicios/M07-01-modularidad-y-reutilizacion/
```

**Pistas:** una sola instancia con `generic map (N => 3)` y un `port map` que conecta los puertos de
`sumador_tresbits` con los del mismo nombre de `sumador_n`. Ya no hacen falta `c1` ni `c2`.

**Lo que buscas:** `sumador_tresbits: 143 casos OK` con el testbench sin tocar, y en `--disp-tree=inst`,
`columnas(0)`, `columnas(1)` y `columnas(2)` dentro de `sumador_tresbits`.

<details>
<summary>Ver solución</summary>

```vhdl
architecture estructural of sumador_tresbits is
begin

  sumador: entity work.sumador_n
    generic map (N => 3)                      -- el mismo diseño, con 3 bits
    port map (a => a, b => b, cin => cin, s => s, cout => cout);

end architecture estructural;
```

De abajo arriba, con sumador_n antes de sumador_tresbits:

```bash
rm -rf build && mkdir -p build
```

Analiza `semisumador.vhd`, `sumador_completo.vhd`, `sumador_n.vhd`, `sumador_tresbits.vhd` y `sumador_tresbits_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build semisumador.vhd sumador_completo.vhd sumador_n.vhd sumador_tresbits.vhd sumador_tresbits_tb.vhd
```

Elabora `sumador_tresbits_tb`:

```bash
ghdl -e --std=08 --workdir=build sumador_tresbits_tb
```

Simula:

```bash
ghdl -r --std=08 --workdir=build sumador_tresbits_tb --assert-level=error --disp-tree=inst
```

```text
sumador_tresbits_tb [entity]
`-sim [arch]
  `-dut [instance]
    `-sumador_tresbits [entity]
      `-estructural [arch]
        `-sumador [instance]
          `-sumador_n [entity]
            `-estructural [arch]
              +-columnas(0) [for-generate]
              | `-sumador_columna [instance]
              |   `-sumador_completo [entity]
…
sumador_tresbits_tb.vhd:82:5:@150ns:(report note): fase 1: 15 casos dirigidos OK
sumador_tresbits_tb.vhd:107:5:@1430ns:(report note): fase 2: 128 casos OK
sumador_tresbits_tb.vhd:110:5:@1440ns:(report note): sumador_tresbits: 143 casos OK
simulation finished @1440ns
```

El árbol tiene un nivel más (`sumador` → `sumador_n` → `columnas(i)`), pero las patillas de
`sumador_tresbits` son las mismas y el testbench, que es la especificación, no lo nota. En un proyecto
real así se sustituye una implementación por otra sin romper a quien la usa. **La regla:** la entidad es
el contrato; mientras no cambie y su testbench pase, la arquitectura se puede rehacer.
Para volver al estado de partida: `git checkout -- ejercicios/M07-01-modularidad-y-reutilizacion` y
`rm ejercicios/M07-01-modularidad-y-reutilizacion/sumador_n.vhd`.

</details>

## Errores frecuentes

| Síntoma | Causa probable | Cómo arreglarlo |
|---------|----------------|-----------------|
| `unit "semisumador" not found in library "work"` | Se analizó un fichero antes que la entidad que instancia, o la librería se borró | Analiza de abajo arriba, o usa `ghdl -i *.vhd` y `ghdl -m <tb>` |
| `architecture "sim" of "sumador_tresbits_tb" is obsoleted by entity "sumador_tresbits"` | Has vuelto a analizar un diseño y no lo que depende de él | Reanaliza también lo de arriba (o usa `ghdl -m`) |
| `no declaration for "c"` al pegar el paso 3 | El bloque del paso 2 no está, o está después de `begin` | La señal va en la zona de declaraciones, entre `architecture … is` y `begin` |
| `missing ";"` o `'generate' is expected` en el paso 4 | Bloque cortado al pegar, o pegado en otro hueco | Pega el bloque entero, con su `end generate columnas;`, debajo de `-- --- PASO 4` |
| `se esperaba cout=… pero el circuito da cout=U` | Falta `cout <= c(N);` | Paso 5 |
| El esquema no muestra los semisumadores | `show` dibuja un nivel; cada instancia es una caja | Es lo esperado; con `flatten` (paso 10) ves todas las puertas |
| En Surfer no aparece `sumador_columna01` | No has desplegado `dut` en **Scopes** | Despliega `sumador_tresbits_tb` → `dut` |

## Conclusiones

### Qué es la jerarquía de componentes

Un diseño hecho de entidades que se instancian unas a otras: `sumador_tresbits` coloca tres
`sumador_completo`, y cada uno, dos `semisumador`. Cada instancia es una **copia** con su etiqueta y su
`port map`; un solo fichero (`semisumador.vhd`) da seis semisumadores en el circuito.

### Cómo debe ser

| Requisito | En el lab |
|-----------|-----------|
| Un fichero por entidad, con el mismo nombre | `semisumador.vhd` → `entity semisumador` |
| Cada pieza con su testbench | `semisumador_tb` (4 casos), `sumador_completo_tb` (8), `sumador_tresbits_tb` (143) |
| Etiquetas con significado en cada instancia | `sumador_columna01`, `semisumador_02` |
| La cabecera dice qué necesita antes | «Necesita: semisumador.vhd analizado ANTES» |
| Tamaños con generics, no copias a mano | `sumador_n` con `N` y `for … generate` |

### Dónde se rompe y cómo lo has detectado

| Fallo | Cómo lo has visto | Qué provoca |
|-------|-------------------|-------------|
| Orden de análisis equivocado | `unit "sumador_completo" not found in library "work"` | No compila; `-i` + `-m` lo resuelve |
| Una pieza de abajo rota | Fallan su testbench y todos los de arriba; el de abajo sigue bien | El testbench más bajo que falla señala la pieza |
| Creer que el esquema está mal | Tres cajas sin puertas; con `flatten`, 15 celdas | Nada: la síntesis aplana; la jerarquía es para leer y probar |

### Cómo se perfecciona

En un proyecto real las piezas van a una librería con su testbench, el orden de análisis lo resuelve la
herramienta (`ghdl -m`, o el gestor del proyecto), los tamaños se fijan con generics y la [regresión](../glosario/07-buenas-practicas.md#regresion)
(`scripts/probar-curso.sh`, `make test`) prueba cada pieza y cada nivel en cada cambio.

### En una frase

> 🔑 Cada pieza se escribe una vez, se prueba sola y se reutiliza con instancias y generics; la jerarquía es para las personas, la síntesis la aplana.
