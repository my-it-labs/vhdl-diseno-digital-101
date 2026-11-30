# Lab — Entity y architecture

[← Página anterior](00-historia-y-conceptos.md) · [Siguiente página →](02-lab-senales-internas.md)

En este lab practicas las dos piezas de todo diseño VHDL: la **[entity](../glosario/02-lenguaje-vhdl.md#entity)** (las patillas) y la
**[architecture](../glosario/02-lenguaje-vhdl.md#architecture)** (lo que hay dentro). El ejercicio es un **semisumador**, el circuito que suma dos bits,
en `ejercicios/M02-01-entity-y-architecture/`: lo lees pieza a pieza, lo analizas, lo elaboras, lo
simulas, lo rompes con los errores de sintaxis más típicos y lo ves en la [placa virtual](../glosario/01-diseno-digital.md#placa-virtual). Al final
escribes tú un **semirrestador**.

### Objetivo

Comprender qué son la entity y la architecture: cómo funcionan, cómo deben ser, cómo se detectan sus
debilidades y cómo se mejoran.

### Punto de partida

- Codespace del curso abierto, con la terminal en `/workspaces/vhdl-diseno-digital-101`.
- Ejercicio: `ejercicios/M02-01-entity-y-architecture/`, con el diseño `semisumador.vhd`, su [testbench](../glosario/01-diseno-digital.md#testbench)
  `semisumador_tb.vhd` y `placa.yaml`.
- Si has tocado los ficheros en otra ocasión, vuelve al estado de partida:

```bash
# Deshace tus cambios en la carpeta del ejercicio
git checkout -- ejercicios/M02-01-entity-y-architecture
```

### Qué está pasando

Piensa en un chip de verdad, por ejemplo un 74HC86 (cuatro puertas XOR). Su hoja de datos tiene dos
partes: el **patillaje** (qué patilla es entrada, cuál es salida, qué tensión acepta) y la **función**
(qué hace por dentro). Quien diseña la placa solo necesita el patillaje para cablearlo; quien diseña el
chip se ocupa de lo de dentro.

VHDL separa igual esas dos cosas:

| En un chip | En VHDL | En este lab |
|------------|---------|-------------|
| Patillaje: nombre, sentido y tipo de cada patilla | `entity` con su `port` | `a`, `b` de entrada; `s`, `cout` de salida; todas de 1 bit (`std_logic`) |
| Lo que hay dentro | `architecture` | Una XOR para la suma y una AND para el acarreo |
| El banco de pruebas que mete valores y mira las salidas | Testbench (`*_tb.vhd`) | Los 4 casos de la [tabla de verdad](../glosario/01-diseno-digital.md#tabla-de-verdad) |

Un semisumador suma dos bits y da dos bits: la **suma** `s` y el **acarreo** `cout` («me llevo una»).
`1 + 1 = 2`, que en binario es `10`: `cout = 1`, `s = 0`.

### 1 — Entrar en la carpeta del ejercicio

Todos los comandos de [GHDL](../glosario/01-diseno-digital.md#ghdl) se ejecutan dentro de la carpeta del ejercicio, donde están sus ficheros.

```bash
# Entra en la carpeta del ejercicio y mira qué hay
cd ejercicios/M02-01-entity-y-architecture
ls
```

**Resultado esperado:**

```text
placa.yaml  semisumador.vhd  semisumador_tb.vhd
```

### 2 — Leer el testbench: la especificación

Antes de mirar el diseño, mira qué se le exige. Abre en el editor
[`semisumador_tb.vhd`](../../ejercicios/M02-01-entity-y-architecture/semisumador_tb.vhd). El corazón son
los cuatro casos:

```vhdl
    --      a    b    s    cout       a + b = cout s
    probar('0', '0', '0', '0');   --  0 + 0 = 0  (0) 00
    probar('0', '1', '1', '0');   --  0 + 1 = 1  (0) 01
    probar('1', '0', '1', '0');   --  1 + 0 = 1  (0) 01
    probar('1', '1', '0', '1');   --  1 + 1 = 2  (1) 10
```

Cada `probar` pone `a` y `b`, espera 10 ns (`wait for T`) y compara con lo esperado. Si no coincide,
el `assert` escribe qué se esperaba y qué da el circuito:

```vhdl
      assert s = es and cout = ecout
        report "a=" & to_string(va) & " b=" & to_string(vb)
             & ": se esperaba cout=" & to_string(ecout) & " s=" & to_string(es)
             & ", pero el circuito da cout=" & to_string(cout) & " s=" & to_string(s)
        severity error;
```

Esta tabla es **la especificación**: el diseño está bien cuando cumple estos cuatro casos.

Fíjate también en cómo el testbench coloca el diseño dentro de sí: `dut: entity work.semisumador`.
`dut` es una **etiqueta** (el nombre de esa pieza dentro del testbench, *Device Under Test*) y
`work.semisumador` dice «la entidad `semisumador` de la [librería](../glosario/01-diseno-digital.md#libreria-work) `work`». Esa librería no se importa
de ningún sitio: es el catálogo de lo que **tú has analizado** en esta carpeta (paso 6).

### 3 — Leer la entity: las patillas

Abre [`semisumador.vhd`](../../ejercicios/M02-01-entity-y-architecture/semisumador.vhd). La primera
pieza, después de `library` y `use`, es la entity:

```vhdl
entity semisumador is           -- ENTITY: las patillas de la caja
  port (
    a, b : in  std_logic;       -- bits a sumar
    s    : out std_logic;       -- suma
    cout : out std_logic        -- acarreo de salida
  );
end entity semisumador;
```

| Parte | Qué dice |
|-------|----------|
| `entity semisumador is … end entity semisumador;` | El nombre de la caja. El nombre del `end` tiene que ser el mismo |
| `port ( … );` | La lista de patillas, separadas por `;`. La última **no** lleva `;` (va el `)`) |
| `a, b : in std_logic` | Dos patillas con el mismo modo y tipo, en una línea. `in`: el circuito solo las lee |
| `s : out std_logic` | Una salida: el circuito la escribe |
| `std_logic` | Un bit de cable con [9 valores](../glosario/02-lenguaje-vhdl.md#std-logic) posibles (`'0'`, `'1'`, `'U'` sin inicializar, `'X'` conflicto…) |

La entity no dice **nada** de qué hace el circuito: solo cómo se conecta.

### 4 — Leer la architecture: lo de dentro

Debajo, en el mismo fichero, está la architecture:

```vhdl
architecture rtl of semisumador is  -- ARCHITECTURE "rtl": lo que hay dentro
  -- zona de declaraciones (aquí no hace falta ninguna)
begin
  s    <= a xor b;              -- dos sentencias concurrentes: dos puertas
  cout <= a and b;
end architecture rtl;
```

| Parte | Qué dice |
|-------|----------|
| `architecture rtl of semisumador` | Una descripción **de** la entidad `semisumador`, llamada `rtl` (*register transfer level*, el nombre habitual de lo sintetizable). Los testbenches suelen llamar a la suya `sim` |
| Entre `is` y `begin` | La zona de declaraciones: [cables internos](../glosario/02-lenguaje-vhdl.md#senal-interna), constantes, tipos. Aquí está vacía |
| Entre `begin` y `end` | Las sentencias. Cada `<=` es una **[asignación concurrente](../glosario/02-lenguaje-vhdl.md#asignacion-concurrente)**: una puerta conectada siempre |
| `s <= a xor b;` | «`s` es, en todo momento, `a` XOR `b`». No es una instrucción que se ejecuta una vez |

> [!NOTE]
> Aquí `<=` significa «se conecta a» (asignar a una señal). En una condición, como `if a <= b`,
> el mismo símbolo es «menor o igual». Lo distingue el sitio en el que está.

### 5 — Analizar los dos ficheros

Analizar es comprobar la sintaxis y los tipos de cada fichero y guardar sus unidades en la librería
`work`. Se analiza **de abajo arriba**: primero el diseño, después el testbench que lo usa.

GHDL no crea la carpeta de trabajo: créala tú.

```bash
mkdir -p build
```

Analiza el diseño y luego el testbench:

```bash
ghdl -a --std=08 --workdir=build semisumador.vhd semisumador_tb.vhd
echo $?   # 0 = sin errores
```

[Ficha de `ghdl -a`](../comandos-lab.md#ghdl-a)

**Resultado esperado:**

```text
0
```

GHDL no dice nada cuando todo está bien. El `0` es el [código de salida](../glosario/06-simulacion.md#assert-level).

### 6 — Mirar el catálogo de la librería `work`

El análisis ha dejado un fichero de texto en `build/`. Míralo: es lo que hace que `entity work.semisumador`
funcione.

```bash
# El catálogo de la librería work: un fichero de texto
cat build/work-obj08.cf
```

**Resultado esperado** (las sumas y las fechas cambian en cada análisis):

```text
v 4
file "/workspaces/vhdl-diseno-digital-101/ejercicios/M02-01-entity-y-architecture/" "semisumador_tb.vhd" "940e1aa8617e6b9c7e1073a03ad071a1e046b662" "20261129064602.409":
  entity semisumador_tb at 4( 183) + 0 on 13;
  architecture sim of semisumador_tb at 10( 337) + 0 on 14;
file "/workspaces/vhdl-diseno-digital-101/ejercicios/M02-01-entity-y-architecture/" "semisumador.vhd" "6ece1a819c247014e2119248d5d83777c40e276b" "20261129064602.409":
  entity semisumador at 5( 148) + 0 on 11;
  architecture rtl of semisumador at 16( 439) + 0 on 12;
```

Cuatro unidades, dos por fichero: `entity semisumador`, `architecture rtl of semisumador`,
`entity semisumador_tb` y `architecture sim of semisumador_tb`. Una entidad «existe» para GHDL porque
está en este catálogo, es decir, porque **se analizó**. Si borras `build/`, deja de existir.

### 7 — Elaborar el testbench

Elaborar es montar el circuito completo: partir del testbench, buscar en `work` todo lo que coloca
dentro (`dut`) y conectar sus patillas. Se le pasa el nombre de la **entidad**, no del fichero.

```bash
# Elabora la entidad de más arriba: el testbench
ghdl -e --std=08 --workdir=build semisumador_tb
echo $?
```

[Ficha de `ghdl -e`](../comandos-lab.md#ghdl-e)

**Resultado esperado:**

```text
0
```

### 8 — Simular

Ahora sí se ejecuta la simulación: el testbench pone cada caso, el tiempo simulado avanza con cada
`wait` y los `assert` comparan.

```bash
# Simula, para con error si falla un assert, y graba las ondas
ghdl -r --std=08 --workdir=build semisumador_tb --assert-level=error --wave=build/wave.ghw
# 0 = todos los casos bien
echo $?
```

[Ficha de `ghdl -r`](../comandos-lab.md#ghdl-r)

**Resultado esperado:**

```text
semisumador_tb.vhd:39:5:@50ns:(report note): semisumador: 4 casos OK
simulation finished @50ns
0
```

Cuatro casos de 10 ns y el `wait for T` final: 50 ns de tiempo simulado. Ningún `assert` ha saltado.

### 9 — Ver las ondas en Surfer

Las ondas son la grabación de esos 50 ns. Ábrelas y añade **todas** las patillas.

```bash
# Abre el fichero de ondas en Surfer
code build/wave.ghw
```

1. En **Scopes**, haz clic en `semisumador_tb` ([cómo añadir señales](../surfer.md#anadir-senales)).
2. En **Variables**, haz clic en `a`, `b`, `s` y `cout`, en ese orden.
3. Haz clic en las ondas en el tramo de 30 ns a 40 ns para poner el cursor ([cursor](../surfer.md#cursores)).

**Resultado esperado:** `a` y `b` recorren `00`, `01`, `10`, `11` cada 10 ns. `s` está a 1 en el
segundo y el tercer tramo; `cout` solo sube en el cuarto (de 30 ns a 50 ns), cuando `a` y `b` valen 1.
Con el cursor en ese tramo, junto a los nombres se lee `a=1`, `b=1`, `s=0`, `cout=1`.

En **Scopes**, dentro de `semisumador_tb` aparece `dut`: es la etiqueta del paso 2. Sus patillas son
las mismas señales que las del testbench, porque el `port map` las conecta.

### 10 — Romper: falta un `;`

El error de sintaxis más común. En `semisumador.vhd`, quita el `;` del final de `s    <= a xor b;`
(línea 19), guarda y vuelve a analizar.

```bash
# Analiza con el ; quitado
ghdl -a --std=08 --workdir=build semisumador.vhd semisumador_tb.vhd
echo $?
```

**Resultado esperado:**

```text
semisumador.vhd:19:18:error: ';' expected at end of signal assignment
  s    <= a xor b              -- dos sentencias concurrentes: dos puertas
                 ^
semisumador.vhd:19:18:error: (found: an identifier)
1
```

| Parte | Qué dice |
|-------|----------|
| `semisumador.vhd:19:18` | Fichero, línea 19, columna 18: justo después de `b` |
| `';' expected at end of signal assignment` | Faltaba el `;` que cierra la asignación |
| `(found: an identifier)` | En su lugar ha encontrado un nombre: el `cout` de la línea siguiente |

GHDL ha seguido leyendo hasta la línea 20 y allí se ha dado cuenta. Por eso, ante un error, mira
también **la línea de antes**. Vuelve a poner el `;`.

### 11 — Romper: `end entity` con otro nombre

En `semisumador.vhd`, cambia la línea 14 `end entity semisumador;` por `end entity sumador;`, guarda
y analiza.

```bash
# Analiza con el nombre del end cambiado
ghdl -a --std=08 --workdir=build semisumador.vhd semisumador_tb.vhd
echo $?
```

**Resultado esperado:**

```text
semisumador.vhd:14:12:error: misspelling, "semisumador" expected
end entity sumador;
           ^
1
```

El nombre del `end` es opcional (`end entity;` vale), pero si lo pones tiene que ser el de la entidad.
Sirve justo para esto: si se te cuela un nombre equivocado, GHDL lo detecta. Deja otra vez
`end entity semisumador;`.

### 12 — Romper: asignar a una entrada

Una entrada la escribe **el exterior**; el circuito solo puede leerla. Añade, debajo de
`cout <= a and b;`, la línea `a    <= '1';`, guarda y analiza.

```bash
# Analiza con una asignación a la entrada a
ghdl -a --std=08 --workdir=build semisumador.vhd semisumador_tb.vhd
echo $?
```

**Resultado esperado:**

```text
semisumador.vhd:21:3:error: port "a" can't be assigned
  a    <= '1';
  ^
1
```

El modo `in` de la entity es un contrato: el compilador impide que el diseño escriba en una patilla de
entrada, igual que en un chip una entrada no puede sacar tensión. Borra esa línea.

### 13 — Romper: reanalizar solo el diseño

Con el fichero ya correcto, analiza **solo** el diseño (como harías tras corregirlo) y elabora el
testbench sin reanalizarlo.

Vuelve a analizar solo el diseño:

```bash
ghdl -a --std=08 --workdir=build semisumador.vhd
```

Intenta elaborar el testbench que se analizó con la versión anterior:

```bash
ghdl -e --std=08 --workdir=build semisumador_tb
echo $?
```

**Resultado esperado:**

```text
*command line*:1:1:error: architecture "sim" of "semisumador_tb" is obsoleted by entity "semisumador"
1
```

La arquitectura `sim` del testbench se analizó contra la versión anterior de la entidad. Al volver a
analizar la entidad, todo lo que depende de ella queda **[obsoleto](../glosario/01-diseno-digital.md#unidad-obsoleta)** y hay que reanalizarlo. Repite el
paso 5 (diseño y testbench, en ese orden) y el paso 7: vuelve a salir `0`.

### 14 — Verlo en la placa virtual

El testbench pasa: ya puedes jugar con el semisumador. Desde la **raíz del repositorio**, arranca la
placa con este ejercicio.

Vuelve a la raíz del repositorio:

```bash
cd /workspaces/vhdl-diseno-digital-101
```

Monta el semisumador en la placa virtual (puerto 8080):

```bash
scripts/placa.sh ejercicios/M02-01-entity-y-architecture
```

[Ficha de `scripts/placa.sh`](../comandos-lab.md#placa-sh) · [La placa virtual](../placa-virtual.md#arrancar)

**Resultado esperado** (última línea):

```text
     0.00ns INFO     cocotb.semisumador                 Placa virtual de 'semisumador' en http://localhost:8080  (Ctrl+C para parar)
```

Abre la página (pestaña **PUERTOS** (PORTS), puerto 8080, **Abrir en el navegador**). En **ENTRADAS** hay dos
interruptores, `a` y `b`; en **SALIDAS**, dos LEDs, `cout` y `s`. Sube los dos interruptores: se
enciende `cout` y `s` queda apagado (`1 + 1 = 10`). En el **Osciloscopio**, la traza `cout&s` pasa a valer
2. En **Esquema sintetizado ([Yosys](../glosario/01-diseno-digital.md#yosys))** se ven dos celdas, `$xor` y `$and`: las dos líneas de la architecture.

La placa enseña; el testbench con `assert` garantiza. Para pararla, `Ctrl+C`.

## Comprueba tu entendimiento

**Las patillas, sin leer la architecture**
Abre la entity de `semisumador.vhd` y di qué patillas tiene el circuito y en qué sentido.
→ Dos entradas (`a`, `b`) y dos salidas (`s`, `cout`), todas de 1 bit `std_logic`. La architecture no hace falta para saberlo.

**Qué hay en `work`**
Borra `build/` y elabora directamente sin analizar: `rm -rf build && mkdir -p build && ghdl -e --std=08 --workdir=build semisumador_tb`.
→ `cannot find entity or configuration semisumador_tb` y código 1: sin análisis no hay nada en el catálogo. Repite los pasos 5 y 7 para volver a tenerlo.

**El último caso**
En [Surfer](../glosario/01-diseno-digital.md#surfer), pon el cursor en 45 ns.
→ `a=1`, `b=1`, `s=0`, `cout=1`: el `wait for T` final deja el último caso visible.

## Investiga

En [VHDL-2008](../glosario/02-lenguaje-vhdl.md#vhdl-2008), que es el estándar del curso, un diseño **puede leer sus propias salidas**. En estándares
anteriores no. Compruébalo: cambia `s    <= a xor b;` por `s    <= (a or b) and not cout;` (la XOR
escrita como «alguno, pero no los dos»), y analiza solo el diseño con el estándar de 1993 y luego todo
con el de 2008.

Con VHDL-93: leer la salida cout está prohibido.

```bash
ghdl -a --std=93 --workdir=build semisumador.vhd
echo $?
```

Con VHDL-2008: se puede, y el testbench sigue pasando.

```bash
ghdl -a --std=08 --workdir=build semisumador.vhd semisumador_tb.vhd
```

Elabora `semisumador_tb`:

```bash
ghdl -e --std=08 --workdir=build semisumador_tb
```

Simula:

```bash
ghdl -r --std=08 --workdir=build semisumador_tb --assert-level=error
echo $?
```

**Resultado esperado:**

```text
semisumador.vhd:19:28:error: port "cout" cannot be read
  s    <= (a or b) and not cout;              -- dos sentencias concurrentes: dos puertas
                           ^
1
semisumador_tb.vhd:39:5:@50ns:(report note): semisumador: 4 casos OK
simulation finished @50ns
0
```

Por eso el curso pone `--std=08` en **todos** los comandos: el lenguaje cambia entre versiones. Vuelve
a dejar `s    <= a xor b;`.

## Experimenta

Cambia la XOR de la suma por una OR: `s    <= a or b;`. Antes de simular, **predice** qué caso de los
cuatro va a fallar mirando la tabla del testbench.

Reanaliza `semisumador.vhd` y `semisumador_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build semisumador.vhd semisumador_tb.vhd
```

Elabora `semisumador_tb`:

```bash
ghdl -e --std=08 --workdir=build semisumador_tb
```

Simula:

```bash
ghdl -r --std=08 --workdir=build semisumador_tb --assert-level=error
echo $?
```

**Resultado esperado:**

```text
semisumador_tb.vhd:25:7:@40ns:(assertion error): a=1 b=1: se esperaba cout=1 s=0, pero el circuito da cout=1 s=1
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

Solo falla `1 + 1`: es el único caso en el que OR y XOR se diferencian. El mensaje dice el instante
(`@40ns`, el final del cuarto caso), la entrada, lo esperado y lo obtenido. El testbench es la
especificación: lo que se arregla es el diseño. Vuelve a poner `xor`.

## Mejora

Los pasos 5 y 13 muestran que el orden de análisis importa y que reanalizar a medias deja unidades
obsoletas. GHDL tiene una forma de no preocuparse: **importar** todos los ficheros y dejar que
**construya** lo que haga falta, en orden.

Registra todos los .vhd de la carpeta en work (no analiza):

```bash
ghdl -i --std=08 --workdir=build *.vhd
```

Analiza lo necesario, en el orden correcto, y elabora:

```bash
ghdl -m --std=08 --workdir=build semisumador_tb
```

Simula como siempre:

```bash
ghdl -r --std=08 --workdir=build semisumador_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

[Ficha de `ghdl -i` + `ghdl -m`](../comandos-lab.md#ghdl-i-m)

**Resultado esperado:**

```text
semisumador_tb.vhd:39:5:@50ns:(report note): semisumador: 4 casos OK
simulation finished @50ns
0
```

Estos tres comandos son lo que hace el atajo del curso `scripts/sim.sh`. Ahora que sabes qué hay
dentro, puedes usarlo desde la raíz del repositorio:

```bash
# Desde la raíz: el mismo flujo en un comando
cd /workspaces/vhdl-diseno-digital-101
scripts/sim.sh ejercicios/M02-01-entity-y-architecture
```

[Ficha de `scripts/sim.sh`](../comandos-lab.md#sim-sh)

**Resultado esperado:**

```text
semisumador_tb.vhd:39:5:@50ns:(report note): semisumador: 4 casos OK
simulation finished @50ns
```

## Constrúyelo tú: tu propio semirrestador

**Qué está pasando:** hasta aquí has leído un diseño que ya estaba escrito. Ahora escribes tú la
architecture de un **semirrestador**, el hermano del semisumador: resta dos bits, `a - b`, y da la
diferencia `d` y el **préstamo** `bout` («pido una prestada», cuando `a` es 0 y `b` es 1). La entity
ya está escrita en el esqueleto, porque es el contrato con el testbench; tú decides lo de dentro.

**Cómo se trabaja en cada paso:**

1. Lees para qué es el paso y qué hace el bloque.
2. Copias el bloque y lo pegas en el fichero, **debajo del comentario de ese paso** (`-- --- PASO N …`), en lugar de la línea `-- (pega aquí el bloque del paso N)`.
3. Guardas y vuelves a simular con los mismos comandos. La salida cambia paso a paso: cada vez fallan menos casos.

### 1 — Abrir el esqueleto y simularlo tal cual

**Para qué:** ver qué exige el testbench y en qué estado está el diseño antes de escribir nada.

**Qué ocurre:** abres en el editor el testbench
[`construye/M02-01-entity-y-architecture/semirrestador_tb.vhd`](../../construye/M02-01-entity-y-architecture/semirrestador_tb.vhd)
(la tabla de los cuatro casos de la resta) y el esqueleto
[`construye/M02-01-entity-y-architecture/semirrestador.vhd`](../../construye/M02-01-entity-y-architecture/semirrestador.vhd):
la entity completa y una architecture con dos huecos, sin ninguna sentencia. Lo simulas sin tocar nada.

Entra en la carpeta de tu semirrestador:

```bash
cd /workspaces/vhdl-diseno-digital-101/construye/M02-01-entity-y-architecture
mkdir -p build
```

Analiza `semirrestador.vhd` y `semirrestador_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build semirrestador.vhd semirrestador_tb.vhd
```

Elabora `semirrestador_tb`:

```bash
ghdl -e --std=08 --workdir=build semirrestador_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build semirrestador_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
semirrestador_tb.vhd:25:7:@10ns:(assertion error): a=0 b=0: se esperaba bout=0 d=0, pero el circuito da bout=U d=U
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** el esqueleto analiza y elabora (la entity y la architecture están bien formadas),
pero nadie escribe `d` ni `bout`: siguen en `'U'`, el valor de una señal que nunca se ha asignado. El
primer caso ya falla y, con `--assert-level=error`, la simulación se para ahí.

### 2 — La diferencia `d`

**Para qué:** que la diferencia salga bien en los cuatro casos.

**Qué ocurre:** escribes una asignación concurrente para `d`. En binario de un bit, la diferencia es 1
cuando `a` y `b` son distintos: la misma XOR que la suma.

Pega debajo de `-- --- PASO 2`:

```vhdl
  -- La diferencia de un bit es 1 cuando a y b son distintos: la misma XOR que la suma
  d <= a xor b;
```

**Resultado esperado:**

```text
semirrestador_tb.vhd:25:7:@10ns:(assertion error): a=0 b=0: se esperaba bout=0 d=0, pero el circuito da bout=U d=0
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** `d` ya da el valor esperado, pero `bout` sigue en `'U'`. El testbench compara las dos
salidas a la vez, así que el primer caso sigue fallando, ahora solo por `bout`.

### 3 — El préstamo `bout`

**Para qué:** completar el semirrestador.

**Qué ocurre:** escribes la segunda sentencia. Solo hay que pedir prestado en `0 - 1`: cuando `a` es 0
**y** `b` es 1.

Pega debajo de `-- --- PASO 3`:

```vhdl
  -- Hay que pedir prestado solo en 0 - 1: a vale 0 y b vale 1
  bout <= (not a) and b;
```

**Resultado esperado:**

```text
semirrestador_tb.vhd:39:5:@50ns:(report note): semirrestador: 4 casos OK
simulation finished @50ns
0
```

**Cómo se lee:** los cuatro casos pasan. Compara con el semisumador: la diferencia es la misma XOR y el
préstamo es una AND con `a` negada. Dos sentencias concurrentes, dos puertas (y un inversor).

### 4 — Verlo en la placa

**Para qué:** jugar con tu propio diseño, como hiciste con el semisumador.

**Qué ocurre:** la carpeta trae su `placa.yaml`; arrancas la placa desde la raíz del repositorio.

```bash
# Desde la raíz: tu semirrestador en la placa virtual
cd /workspaces/vhdl-diseno-digital-101
scripts/placa.sh construye/M02-01-entity-y-architecture
```

**Resultado esperado** (última línea):

```text
     0.00ns INFO     cocotb.semirrestador               Placa virtual de 'semirrestador' en http://localhost:8080  (Ctrl+C para parar)
```

**Cómo se lee:** con `a` abajo y `b` arriba (`0 - 1`) se encienden los dos LEDs, `bout` y `d`: el
resultado es `11`, que con signo es -1. Con los dos arriba (`1 - 1`) se apagan los dos. `Ctrl+C` para
parar.

## Reto

### 1 — Dos architectures para la misma entity

**La situación:** un compañero dice que la XOR no hace falta: se puede escribir con AND, OR y NOT,
`(a and not b) or (not a and b)`. Quieres comprobarlo sin borrar la architecture `rtl`, que funciona.

**Qué haces:** en `ejercicios/M02-01-entity-y-architecture/semisumador.vhd`, debajo de
`end architecture rtl;`, escribes una **segunda** architecture del mismo `semisumador`, llamada
`puertas`, con la suma escrita así. En el testbench, haces que `dut` use esa architecture y no otra.
Analizas, elaboras y simulas.

**Pistas:** una entity puede tener varias architectures, cada una con su nombre. Para elegir una al
colocar la entidad: `entity work.nombre_entidad(nombre_architecture)`. En el catálogo
`build/work-obj08.cf` verás las dos.

**Lo que buscas:** `semisumador: 4 casos OK` con `dut` usando la architecture `puertas`, y el catálogo
con `architecture rtl of semisumador` y `architecture puertas of semisumador`.

<details>
<summary>Ver solución</summary>

Al final de `semisumador.vhd`:

```vhdl
-- Otra forma de describir lo mismo: la XOR hecha con AND, OR y NOT
architecture puertas of semisumador is
begin
  s    <= (a and not b) or (not a and b);
  cout <= a and b;
end architecture puertas;
```

En `semisumador_tb.vhd`, la línea del `dut`:

```vhdl
  dut: entity work.semisumador(puertas)  -- la entidad está en work porque se analizó antes
```

Borra la librería `work` (`build/`):

```bash
rm -rf build && mkdir -p build
```

Analiza `semisumador.vhd` y `semisumador_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build semisumador.vhd semisumador_tb.vhd
grep architecture build/work-obj08.cf
```

Elabora `semisumador_tb`:

```bash
ghdl -e --std=08 --workdir=build semisumador_tb
```

Simula:

```bash
ghdl -r --std=08 --workdir=build semisumador_tb --assert-level=error
echo $?
```

```text
  architecture sim of semisumador_tb at 10( 337) + 0 on 15;
  architecture rtl of semisumador at 16( 439) + 0 on 12;
  architecture puertas of semisumador at 24( 765) + 0 on 13;
semisumador_tb.vhd:39:5:@50ns:(report note): semisumador: 4 casos OK
simulation finished @50ns
0
```

El compañero tiene razón: las dos descripciones dan la misma tabla de verdad, y la [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) las
convertiría en el mismo circuito. Si no pones `(puertas)`, GHDL usa la **última** architecture
analizada de esa entidad, lo que depende del orden del fichero: mejor decirlo explícitamente.
**La regla:** la entity es el contrato y puede tener varias architectures; quien la usa elige cuál con
`entity work.X(arq)`.

</details>

## Errores frecuentes

| Síntoma | Causa probable | Cómo arreglarlo |
|---------|----------------|-----------------|
| `';' expected at end of signal assignment` | Falta el `;` al final de la línea indicada (o de la anterior) | Añade el `;` |
| `misspelling, "x" expected` | El nombre del `end entity` / `end architecture` no coincide | Pon el mismo nombre o déjalo solo como `end entity;` |
| `port "a" can't be assigned` | Una sentencia escribe en una patilla `in` | Las entradas solo se leen; si necesitas escribirla, no es una entrada |
| `port "cout" cannot be read` | Se está analizando con `--std=93` (o sin `--std=08`) | Pon `--std=08` en todos los comandos |
| `unit "x" not found in library "work"` | El nombre de `entity work.x` está mal escrito, o no se analizó antes | Corrige el nombre o analiza primero el fichero del diseño |
| `architecture "sim" of "x_tb" is obsoleted by entity "x"` | Has reanalizado el diseño y no el testbench | Reanaliza los dos, en orden, o usa `ghdl -i` + `ghdl -m` |
| Todo sale `'U'` en el mensaje del `assert` | Las salidas no se asignan en la architecture | Escribe una sentencia `salida <= …;` para cada salida |

```bash
# Si te pierdes, vuelve al estado de partida del ejercicio
git checkout -- ejercicios/M02-01-entity-y-architecture
```

## Conclusiones

### Qué son la entity y la architecture

```text
              entity semisumador  (las patillas)
            ┌───────────────────────────────┐
   a  ──in──┤   architecture rtl            ├──out── s
   b  ──in──┤     s    <= a xor b;          ├──out── cout
            │     cout <= a and b;          │
            └───────────────────────────────┘
```

La entity es la caja vista desde fuera: nombre, sentido y tipo de cada patilla. La architecture es lo
de dentro: declaraciones entre `is` y `begin`, sentencias concurrentes entre `begin` y `end`. Una
entity puede tener varias architectures con nombre.

### Cómo debe ser

| Requisito | En el lab |
|-----------|-----------|
| Cada patilla con su modo (`in`/`out`) y su tipo | `a, b : in std_logic`; `s, cout : out std_logic` |
| El nombre del `end` coincide con el de la unidad | `end entity semisumador;`, `end architecture rtl;` |
| Cada salida tiene una sentencia que la escribe | `s <= …;` y `cout <= …;` |
| Las entradas solo se leen | `a <= '1'` no analiza |
| Se analiza de abajo arriba y con `--std=08` | Diseño, después testbench |
| Un testbench que dice esperado y obtenido | `se esperaba cout=1 s=0, pero el circuito da cout=1 s=1` |

### Dónde se rompe y cómo lo has detectado

| Fallo | Cómo lo has visto | Qué provoca |
|-------|-------------------|-------------|
| Falta un `;` | `ghdl -a`: `';' expected`, línea 19 | No analiza |
| `end entity` con otro nombre | `misspelling, "semisumador" expected` | No analiza |
| Asignar a una entrada | `port "a" can't be assigned` | No analiza |
| Reanalizar solo el diseño | `ghdl -e`: `is obsoleted by entity` | No elabora |
| `or` en lugar de `xor` | El `assert` del caso `1 + 1`, a los 40 ns | Analiza, simula y da un resultado incorrecto |

Los cuatro primeros los para el compilador; el último solo lo encuentra el testbench.

### Cómo se perfecciona

En un proyecto real, el editor (VHDL LS) marca los errores de sintaxis mientras escribes, antes de
analizar; el flujo `ghdl -i` + `ghdl -m` (o `scripts/sim.sh`) evita los problemas de orden; y cada
entidad tiene su testbench, que se vuelve a pasar con cada cambio. Elegir la architecture con
`entity work.X(arq)` permite comparar dos descripciones con el mismo testbench.

### En una frase

> 🔑 La entity dice cómo se conecta el circuito, la architecture qué hace, y el testbench si lo hace bien.
