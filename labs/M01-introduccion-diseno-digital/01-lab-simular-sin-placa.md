# Lab — Simular un circuito sin placa

[← Página anterior](00-sistemas-digitales.md) · [Siguiente página →](02-lab-puertas-y-tablas-de-verdad.md)

En este lab practicas la **simulación de un circuito digital** con [GHDL](../glosario/01-diseno-digital.md#ghdl), en sus [tres fases](../glosario/01-diseno-digital.md#flujo-ghdl) (analizar,
elaborar, ejecutar), con el ejercicio más pequeño posible: una puerta AND y una XOR
(`ejercicios/M01-01-simular-sin-placa/`). Lees su [testbench](../glosario/01-diseno-digital.md#testbench) como especificación, simulas, miras las
ondas en [Surfer](../glosario/01-diseno-digital.md#surfer), rompes el circuito y el flujo a propósito para ver cómo avisa cada error, y terminas
manejando la puerta en la [placa virtual](../glosario/01-diseno-digital.md#placa-virtual).

### Objetivo

Comprender qué es la simulación de un circuito digital (analizar, elaborar, ejecutar): cómo funciona,
cómo debe ser, cómo se detectan sus debilidades y cómo se mejora.

### Punto de partida

- Codespace del curso abierto, con la terminal en la raíz del repositorio (`/workspaces/vhdl-diseno-digital-101`).
- Ejercicio: `ejercicios/M01-01-simular-sin-placa/`, con el diseño `puerta_and.vhd`, su testbench
  `puerta_and_tb.vhd` y `placa.yaml` para la placa virtual.
- Si ya has tocado los ficheros en otro momento, vuelve al estado de partida:

```bash
# Deshace tus cambios en la carpeta del ejercicio
git checkout -- ejercicios/M01-01-simular-sin-placa
```

### Qué está pasando

En un proyecto real, un circuito digital se describe en VHDL y termina en una FPGA. Pero nadie carga
un diseño en el chip para ver si funciona: primero se **simula**. Un programa (aquí, GHDL) calcula qué
valor tendría cada cable en cada instante, mientras otro fichero VHDL, el **testbench**, hace de mundo
exterior: mueve las entradas y comprueba que las salidas son las que deben.

| En un proyecto real | En este lab |
|---------------------|-------------|
| El circuito que irá en el chip | `puerta_and.vhd`: una AND (`y`) y una XOR (`z`) |
| La especificación: qué debe hacer | `puerta_and_tb.vhd`: la [tabla de verdad](../glosario/01-diseno-digital.md#tabla-de-verdad), con un `assert` por caso |
| El simulador del fabricante o uno libre | GHDL 4.1, en la terminal |
| El osciloscopio del laboratorio | Surfer, que dibuja las ondas grabadas |
| La placa de pruebas con interruptores | La placa virtual, en el navegador |

Simular no es [emular](../glosario/01-diseno-digital.md#simular-no-es-emular): GHDL no imita ningún chip, calcula lo que tu descripción dice, en un tiempo
**simulado** (los `10 ns` de cada caso no tienen nada que ver con lo que tarda tu ordenador).

### 1 — Comprobar el entorno

Antes de nada, comprueba que el Codespace tiene todas las herramientas del curso: GHDL, la [librería](../glosario/01-diseno-digital.md#libreria-work)
que usa la placa virtual, [Yosys](../glosario/01-diseno-digital.md#yosys) para los esquemas y cocotb.

```bash
# Pregunta su versión a cada herramienta del curso
scripts/comprobar-entorno.sh
```

[Ficha de `comprobar-entorno.sh`](../comandos-lab.md#comprobar-entorno-sh)

**Resultado esperado:**

```text
Herramientas del curso:
  ghdl       GHDL 4.1.0 (Ubuntu 4.1.0+dfsg-0ubuntu2.1) [Dunoon edition]
  vpi        /usr/lib/ghdl/mcode/libghdlvpi.so
  yosys      Yosys 0.33 (git sha1 2584903a060)
  dot        dot - graphviz version 2.43.0 (0)
  cocotb     2.1.0
  make       GNU Make 4.3
Entorno listo
```

Cada línea es una herramienta encontrada. Si alguna dice `FALTA`, la instalación del Codespace no
terminó; la ficha dice cómo relanzarla.

### 2 — Entrar en la carpeta del ejercicio

Todos los comandos de GHDL se lanzan **dentro** de la carpeta del ejercicio: los ficheros se nombran sin ruta.

```bash
# Entra en la carpeta y mira qué hay
cd ejercicios/M01-01-simular-sin-placa
ls
```

**Resultado esperado:**

```text
placa.yaml
puerta_and.vhd
puerta_and_tb.vhd
```

Dos ficheros VHDL (el diseño y su testbench) y la descripción de la placa virtual.

### 3 — Leer el testbench: la especificación

Antes que el diseño, lee qué se le pide. Abre en el editor
[`puerta_and_tb.vhd`](../../ejercicios/M01-01-simular-sin-placa/puerta_and_tb.vhd). Lo importante:

```vhdl
  constant T : time := 10 ns;   -- duración de cada caso
  signal a, b, y, z : std_logic;
begin

  dut: entity work.puerta_and   -- DUT = Device Under Test, el circuito que se prueba
    port map (a => a, b => b, y => y, z => z);

  estimulos: process
    -- Aplica un caso, espera y compara las salidas con lo esperado
    procedure probar(va, vb, ey, ez : std_logic) is
    begin
      a <= va;
      b <= vb;
      wait for T;               -- el tiempo solo avanza con wait
      assert y = ey and z = ez
        report "a=" & to_string(va) & " b=" & to_string(vb)
             & ": se esperaba y=" & to_string(ey) & " z=" & to_string(ez)
             & ", pero el circuito da y=" & to_string(y) & " z=" & to_string(z)
        severity error;
    end procedure;
  begin
    --      a    b    y    z
    probar('0', '0', '0', '0');
    probar('0', '1', '0', '1');
    probar('1', '0', '0', '1');
    probar('1', '1', '1', '0');
    wait for T;                 -- deja visible el último caso en las ondas

    report "puerta_and: 4 casos OK";
    std.env.finish;             -- fin de la simulación
```

Cómo se lee:

| Pieza | Qué es |
|-------|--------|
| `entity puerta_and_tb` sin `port` | El testbench no tiene patillas: es el mundo exterior |
| `dut: entity work.puerta_and port map (…)` | Coloca el circuito y conecta sus patillas a las señales del testbench |
| `probar('0', '1', '0', '1')` | Una fila de la tabla de verdad: con `a=0 b=1` se espera `y=0` (AND) y `z=1` (XOR) |
| `wait for T` | Deja pasar 10 ns simulados para que el circuito responda; sin `wait`, el tiempo no avanza |
| `assert … report … severity error` | Si la salida no es la esperada, escribe qué se esperaba y qué da el circuito |

El testbench es la especificación: cuatro filas, las cuatro combinaciones posibles de dos bits.

### 4 — Leer el diseño

Ahora sí, abre [`puerta_and.vhd`](../../ejercicios/M01-01-simular-sin-placa/puerta_and.vhd):

```vhdl
entity puerta_and is            -- ENTITY: la caja negra, solo sus patillas
  port (
    a, b : in  std_logic;       -- dos entradas de 1 bit
    y    : out std_logic;       -- a AND b
    z    : out std_logic        -- a XOR b
  );
end entity puerta_and;

architecture rtl of puerta_and is   -- ARCHITECTURE: lo que hay dentro
begin
  y <= a and b;                 -- asignación concurrente: un cable siempre activo
  z <= a xor b;
end architecture rtl;
```

La `entity` dice qué patillas tiene la caja; la `architecture`, qué hay dentro: dos puertas. `y <= a and b`
no es una instrucción que se ejecuta una vez, es un **cable** conectado para siempre a la salida de una
puerta AND. VHDL describe hardware, no un programa.

### 5 — Crear la carpeta de trabajo

GHDL guarda lo que analiza en una librería llamada `work`. Con `--workdir=build` la guarda en `build/`,
pero **no crea la carpeta**: la creas tú.

```bash
# Crea la carpeta de trabajo de GHDL (si ya existe, no hace nada)
mkdir -p build
```

**Resultado esperado:** ninguna salida. `build/` está en el `.gitignore` del curso: lo que hay dentro se
regenera siempre.

### 6 — Analizar el diseño y el testbench

La primera fase es **analizar**: GHDL lee cada fichero, comprueba sintaxis y tipos y guarda sus unidades
en `work`. El orden importa: **de abajo arriba**, primero lo que otros usan (el diseño) y al final el
testbench, que lo usa.

```bash
# Analiza: primero el diseño, después el testbench que lo instancia
ghdl -a --std=08 --workdir=build puerta_and.vhd puerta_and_tb.vhd
```

[Ficha de `ghdl -a`](../comandos-lab.md#ghdl-a)

**Resultado esperado:** ninguna salida. Un análisis correcto no dice nada.

### 7 — Ver el catálogo de la librería `work`

Lo analizado queda en `build/work-obj08.cf`. Es un fichero de **texto**: ábrelo para ver qué ha guardado GHDL.

```bash
# Muestra el catálogo de la librería work
cat build/work-obj08.cf
```

**Resultado esperado** (las sumas y la fecha cambian en cada análisis):

```text
v 4
file "/workspaces/vhdl-diseno-digital-101/ejercicios/M01-01-simular-sin-placa/" "puerta_and_tb.vhd" "a95bbf349d3ea480a4c0876bfc7b595629d5f5e9" "20261129064432.747":
  entity puerta_and_tb at 3( 159) + 0 on 13;
  architecture sim of puerta_and_tb at 9( 312) + 0 on 14;
file "/workspaces/vhdl-diseno-digital-101/ejercicios/M01-01-simular-sin-placa/" "puerta_and.vhd" "5f46eb431752c42e68dcb80c5d01f241cfb8e3dc" "20261129064432.747":
  entity puerta_and at 4( 101) + 0 on 11;
  architecture rtl of puerta_and at 15( 402) + 0 on 12;
```

Cuatro unidades: la entidad y la arquitectura de cada fichero, con la línea donde empiezan (`at 4`, `at 15`).
Por eso el testbench puede escribir `entity work.puerta_and`: la entidad está en `work` porque se
**analizó**, no porque se «importe». El `08` del nombre es el estándar [VHDL-2008](../glosario/02-lenguaje-vhdl.md#vhdl-2008) (`--std=08`).

### 8 — Elaborar el testbench

La segunda fase es **elaborar**: GHDL parte de la entidad de más arriba, el testbench, busca en `work` todo
lo que [instancia](../glosario/07-buenas-practicas.md#instancia) y conecta las patillas. Se le pasa la **entidad**, no el fichero.

```bash
# Elabora el circuito completo a partir del testbench
ghdl -e --std=08 --workdir=build puerta_and_tb
```

[Ficha de `ghdl -e`](../comandos-lab.md#ghdl-e)

**Resultado esperado:** ninguna salida.

### 9 — Ejecutar la simulación

La tercera fase es **ejecutar**: el testbench mueve las entradas, el tiempo simulado avanza con cada
`wait` y los `assert` comparan. Con `--assert-level=error`, la simulación se para con error si un `assert`
falla; con `--wave`, graba las ondas para Surfer. Después, el [código de salida](../glosario/06-simulacion.md#assert-level) del comando dice si ha ido bien.

```bash
# Simula, para con error si un assert falla y graba las ondas
ghdl -r --std=08 --workdir=build puerta_and_tb --assert-level=error --wave=build/wave.ghw
# Código de salida: 0 = todo bien, 1 = algún assert ha fallado
echo $?
```

[Ficha de `ghdl -r`](../comandos-lab.md#ghdl-r)

**Resultado esperado:**

```text
puerta_and_tb.vhd:38:5:@50ns:(report note): puerta_and: 4 casos OK
simulation finished @50ns
0
```

| Parte | Qué significa |
|-------|---------------|
| `puerta_and_tb.vhd:38:5` | Fichero, línea y columna del `report` que ha escrito el mensaje |
| `@50ns` | Instante simulado: cuatro casos de 10 ns más el `wait for T` final |
| `(report note): puerta_and: 4 casos OK` | El texto del `report` |
| `0` | El código de salida: ningún `assert` ha fallado |

### 10 — Ver las ondas en Surfer

Las ondas son una **grabación** de la simulación: lo que valía cada señal en cada instante. Ábrelas y
lee en ellas la tabla de verdad.

1. En el **Explorador** de VS Code, abre `ejercicios/M01-01-simular-sin-placa/build/` y haz clic en
   `wave.ghw`. Se abre con Surfer ([cómo abrirlo](../surfer.md#abrir)).
2. En el panel **Scopes**, haz clic en `puerta_and_tb`.
3. En el panel **Variables**, haz clic en `a`, `b`, `y` y `z`, por ese orden ([añadir señales](../surfer.md#anadir-senales)).
4. Haz clic en las ondas dentro de cada tramo de 10 ns para poner el cursor y leer los valores ([cursor](../surfer.md#cursores)).

```bash
# Alternativa desde la terminal (en la carpeta del ejercicio)
code build/wave.ghw
```

**Resultado esperado:** cuatro ondas de un bit, con un tramo por caso del testbench:

| Tramo | `a` | `b` | `y` (AND) | `z` (XOR) |
|-------|:---:|:---:|:---------:|:---------:|
| 0–10 ns | 0 | 0 | 0 | 0 |
| 10–20 ns | 0 | 1 | 0 | 1 |
| 20–30 ns | 1 | 0 | 0 | 1 |
| 30–40 ns | 1 | 1 | 1 | 0 |
| 40–50 ns | 1 | 1 | 1 | 0 |

La tabla de verdad, puesta en el tiempo. El tramo 40–50 ns repite el último caso: es el `wait for T`
final, que existe para que el último caso se vea entero. En Surfer no verás los mensajes de `report` ni
`assert`: salen en la terminal ([lo que no verás](../surfer.md#no-se-ve)).

### 11 — Romper el diseño: un `or` donde iba un `and`

Ahora rompes el circuito a propósito para ver cómo avisa el testbench. En `puerta_and.vhd`, línea 17,
cambia `and` por `or`:

```vhdl
  y <= a or b;                  -- ROTO a propósito: debería ser a and b
```

Guarda, reanaliza los dos ficheros, elabora y simula **sin** `--assert-level=error`.

Reanaliza `puerta_and.vhd` y `puerta_and_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build puerta_and.vhd puerta_and_tb.vhd
```

Elabora `puerta_and_tb`:

```bash
ghdl -e --std=08 --workdir=build puerta_and_tb
```

Simula SIN `--assert-level=error`:

```bash
ghdl -r --std=08 --workdir=build puerta_and_tb
echo $?
```

**Resultado esperado:**

```text
puerta_and_tb.vhd:24:7:@20ns:(assertion error): a=0 b=1: se esperaba y=0 z=1, pero el circuito da y=1 z=1
puerta_and_tb.vhd:24:7:@30ns:(assertion error): a=1 b=0: se esperaba y=0 z=1, pero el circuito da y=1 z=1
puerta_and_tb.vhd:38:5:@50ns:(report note): puerta_and: 4 casos OK
simulation finished @50ns
0
```

El testbench ha visto el fallo en los dos casos donde OR y AND se diferencian (`a=0 b=1` y `a=1 b=0`) y
dice qué esperaba y qué da el circuito. Pero GHDL, por defecto, **no para**: sigue, escribe «4 casos OK»
y termina con `0`. Un script o una integración continua que solo mire el código de salida daría el
diseño por bueno.

### 12 — El mismo fallo con `--assert-level=error`

Simula otra vez, ahora con la opción que convierte un `assert` fallido en un error de la simulación.

```bash
# Simula CON --assert-level=error
ghdl -r --std=08 --workdir=build puerta_and_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
puerta_and_tb.vhd:24:7:@20ns:(assertion error): a=0 b=1: se esperaba y=0 z=1, pero el circuito da y=1 z=1
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

Se para en el primer fallo (`@20ns`) y sale con `1`. Por eso todos los comandos del curso llevan
`--assert-level=error`.

> [!IMPORTANT]
> El testbench es la especificación. Si un caso falla, **se arregla el diseño, no el testbench**. Cambiar
> el `'0'` esperado por un `'1'` para que «pase» deja un testbench que ya no comprueba una AND.

Arregla el diseño volviendo al fichero original:

```bash
# Devuelve puerta_and.vhd a su estado de partida (y <= a and b)
git checkout -- puerta_and.vhd
```

### 13 — Romper el flujo: reanalizar solo el diseño

Otro fallo típico no está en el VHDL, sino en el orden de los comandos. Reanaliza **solo** el diseño
(como harías tras arreglarlo) e intenta elaborar el testbench.

Reanaliza solo el diseño:

```bash
ghdl -a --std=08 --workdir=build puerta_and.vhd
```

Intenta elaborar el testbench:

```bash
ghdl -e --std=08 --workdir=build puerta_and_tb
echo $?
```

**Resultado esperado:**

```text
*command line*:1:1:error: architecture "sim" of "puerta_and_tb" is obsoleted by entity "puerta_and"
1
```

El testbench se analizó contra la versión anterior de `puerta_and`. Al reanalizar la entidad, todo lo que
depende de ella queda **[obsoleto](../glosario/01-diseno-digital.md#unidad-obsoleta)**: GHDL no se arriesga a conectar un testbench con una entidad que puede
haber cambiado de patillas.

### 14 — Arreglarlo: reanalizar lo que depende, o dejar que GHDL busque el orden

Hay dos arreglos. El directo es reanalizar también el testbench. El otro es dejar el orden a GHDL:
`ghdl -i` registra los ficheros y `ghdl -m` analiza lo que haga falta, en orden, y elabora.

Arreglo 1: reanaliza `puerta_and_tb.vhd`.

```bash
ghdl -a --std=08 --workdir=build puerta_and_tb.vhd
```

Elabora `puerta_and_tb`:

```bash
ghdl -e --std=08 --workdir=build puerta_and_tb
echo $?
```

**Resultado esperado:**

```text
0
```

Arreglo 2: vuelve a dejarlo obsoleto y que GHDL resuelva las dependencias.

```bash
ghdl -a --std=08 --workdir=build puerta_and.vhd
```

Registra los ficheros en `work`:

```bash
ghdl -i --std=08 --workdir=build *.vhd
```

Analiza lo que haga falta, en orden, y elabora `puerta_and_tb`:

```bash
ghdl -m --std=08 --workdir=build puerta_and_tb
```

Simula:

```bash
ghdl -r --std=08 --workdir=build puerta_and_tb --assert-level=error
echo $?
```

[Ficha de `ghdl -i` + `ghdl -m`](../comandos-lab.md#ghdl-i-m)

**Resultado esperado:**

```text
puerta_and_tb.vhd:38:5:@50ns:(report note): puerta_and: 4 casos OK
simulation finished @50ns
0
```

`ghdl -m` ha visto que el testbench estaba obsoleto, lo ha reanalizado y ha elaborado: la simulación
vuelve a pasar.

### 15 — Romper el flujo: analizar en el orden equivocado

La última trampa: en una librería `work` vacía, analizar el testbench **antes** que el diseño.

Empieza con una librería work vacía:

```bash
rm -rf build
mkdir -p build
```

Analiza en el orden equivocado: el testbench primero.

```bash
ghdl -a --std=08 --workdir=build puerta_and_tb.vhd puerta_and.vhd
echo $?
```

**Resultado esperado:**

```text
puerta_and_tb.vhd:14:20:error: unit "puerta_and" not found in library "work"
  dut: entity work.puerta_and   -- DUT = Device Under Test, el circuito que se prueba
                   ^
1
```

Al analizar el testbench, `puerta_and` todavía no está en `work`. El orden es **de abajo arriba**; con
`ghdl -i` + `ghdl -m` no tienes que pensar en él. Deja la librería bien con el orden correcto:

```bash
# Analiza en el orden correcto: diseño y después testbench
ghdl -a --std=08 --workdir=build puerta_and.vhd puerta_and_tb.vhd
```

### 16 — El atajo: `scripts/sim.sh`

Ya sabes qué hace cada fase. El curso trae un atajo que encadena `mkdir -p build`, `ghdl -i`, `ghdl -m` y
`ghdl -r --assert-level=error --wave=build/wave.ghw`. Se lanza desde la raíz del repositorio.

Vuelve a la raíz del repositorio:

```bash
cd /workspaces/vhdl-diseno-digital-101
```

Simula la carpeta del ejercicio con el atajo:

```bash
scripts/sim.sh ejercicios/M01-01-simular-sin-placa
echo $?
```

[Ficha de `scripts/sim.sh`](../comandos-lab.md#sim-sh)

**Resultado esperado:**

```text
puerta_and_tb.vhd:38:5:@50ns:(report note): puerta_and: 4 casos OK
simulation finished @50ns
0
```

La misma salida que a mano. Úsalo cuando quieras; cuando algo falle, vuelve a los comandos explícitos
para ver en qué fase.

### 17 — Manejar la puerta en la placa virtual

El testbench ya pasa: ahora juega con el circuito. La placa virtual simula el **diseño** (no el
testbench) «en vivo» y lo enseña en el navegador con un interruptor por entrada y un LED por salida.

```bash
# Monta puerta_and en la placa virtual (desde la raíz del repositorio)
scripts/placa.sh ejercicios/M01-01-simular-sin-placa
```

[Ficha de `scripts/placa.sh`](../comandos-lab.md#placa-sh) · [Hoja de la placa virtual](../placa-virtual.md#arrancar)

**Resultado esperado** (última línea; antes salen los mensajes de carga de cocotb):

```text
     0.00ns INFO     cocotb.puerta_and                  Placa virtual de 'puerta_and' en http://localhost:8080  (Ctrl+C para parar)
```

Codespaces abre la página; si no, pestaña **PUERTOS** (PORTS) → puerto **8080** («Placa virtual») → **Abrir en el navegador**.
En la página:

1. En **ENTRADAS**, sube el interruptor `a`. En **SALIDAS**, `y` sigue apagado y `z` se enciende (`1 xor 0 = 1`).
2. Sube también `b`: `y` se enciende y `z` se apaga (`1 and 1 = 1`, `1 xor 1 = 0`).
3. Baja `a`: `y` se apaga y `z` se vuelve a encender.
4. Mira el **Osciloscopio · tiempo simulado**: cada movimiento de un interruptor aparece como un flanco
   de `a` o `b`, y en el mismo instante cambian `y` y `z`. Un [circuito combinacional](../glosario/01-diseno-digital.md#combinacional-secuencial) responde a la entrada
   de ahora.
5. Baja hasta **Esquema sintetizado (Yosys)**: dos celdas, `$and` y `$xor`.

Para terminar, `Ctrl+C` en la terminal. La placa enseña; el testbench con `assert` garantiza: en la placa
has probado tres combinaciones, el testbench prueba las cuatro cada vez.

## Comprueba tu entendimiento

**El código de salida dice la verdad**
Cambia otra vez `and` por `or` en `puerta_and.vhd`, simula con `scripts/sim.sh ejercicios/M01-01-simular-sin-placa`
y mira `echo $?`.
→ Un `(assertion error)` con `a=0 b=1`, `ghdl:error: simulation failed` y `1`. Vuelve a dejarlo con
`git checkout -- ejercicios/M01-01-simular-sin-placa`.

**La entidad está en `work` porque se analizó**
Dentro de la carpeta del ejercicio, borra `build/`, créala y analiza solo `puerta_and.vhd`; mira el catálogo.
→ `build/work-obj08.cf` tiene `entity puerta_and` y `architecture rtl of puerta_and`, y ninguna unidad del testbench.

**El tiempo de las ondas**
En Surfer, pon el cursor a los 25 ns.
→ `a = 1`, `b = 0`, `y = 0`, `z = 1`: el tercer caso del testbench.

## Investiga

El catálogo `work-obj08.cf` se puede leer a mano, pero GHDL también te dice qué hay en una librería.
Dentro de la carpeta del ejercicio, con el diseño y el testbench analizados:

```bash
# Lista las unidades de la librería work
ghdl --dir --std=08 --workdir=build
```

```text
# Library work
# Directory: build/
entity puerta_and
architecture rtl of puerta_and
entity puerta_and_tb
architecture sim of puerta_and_tb
```

Con esto puedes responder tus propias preguntas sobre la librería: ¿qué queda en `work` después del paso 15,
cuando el análisis falla en el testbench? ¿Y si analizas dos veces el mismo fichero? Prueba y lista.

## Experimenta

Cada caso del testbench dura `T = 10 ns`. Cambia la constante en `puerta_and_tb.vhd` a `20 ns`:

```vhdl
  constant T : time := 20 ns;   -- duración de cada caso
```

Antes de simular, predice: ¿en qué instante saldrá el mensaje «4 casos OK»? ¿Cambia algo en `y` y `z`?

Reanaliza `puerta_and.vhd` y `puerta_and_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build puerta_and.vhd puerta_and_tb.vhd
```

Elabora `puerta_and_tb`:

```bash
ghdl -e --std=08 --workdir=build puerta_and_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build puerta_and_tb --assert-level=error --wave=build/wave.ghw
```

```text
puerta_and_tb.vhd:38:5:@100ns:(report note): puerta_and: 4 casos OK
simulation finished @100ns
0
```

Cinco esperas de 20 ns: `@100ns`. Las salidas son las mismas y en Surfer cada tramo dura el doble. El
tiempo simulado lo decide el testbench; el circuito combinacional no tiene ningún tiempo propio. Vuelve a
dejar `10 ns` (`git checkout -- puerta_and_tb.vhd`).

## Reto

### 1 — Una salida nueva, con la especificación primero

**La situación:** se pide añadir a la caja una tercera salida, `w = a NOR b`. Un compañero propone
escribir la puerta y «ya se mirará en la placa». Tú vas a hacerlo al revés: primero la especificación.

**Qué haces:**

1. En `puerta_and_tb.vhd`, añade la señal `w`, conéctala en el `port map`, añade un parámetro `ew` a
   `probar` (también en el `assert` y en el mensaje) y una columna más a los cuatro casos.
2. Analiza los dos ficheros **antes** de tocar el diseño y mira qué dice GHDL.
3. Añade `w` al `port` de `puerta_and.vhd` y su asignación en la `architecture`. Simula.

**Pistas:** la última patilla del `port` no lleva `;`; al añadir otra, la anterior sí. La tabla de NOR
está en la [página de teoría](00-sistemas-digitales.md#puertas-lógicas). Empieza con `rm -rf build && mkdir -p build`.

**Lo que buscas:** en el paso 2, un error que dice que `w` no existe en la entidad; en el paso 3, «4 casos OK» y `0`.

<details>
<summary>Ver solución</summary>

Cambios en el testbench:

```vhdl
  signal a, b, y, z, w : std_logic;
  -- …
    port map (a => a, b => b, y => y, z => z, w => w);
  -- …
    procedure probar(va, vb, ey, ez, ew : std_logic) is
    begin
      a <= va;
      b <= vb;
      wait for T;
      assert y = ey and z = ez and w = ew
        report "a=" & to_string(va) & " b=" & to_string(vb)
             & ": se esperaba y=" & to_string(ey) & " z=" & to_string(ez) & " w=" & to_string(ew)
             & ", pero el circuito da y=" & to_string(y) & " z=" & to_string(z) & " w=" & to_string(w)
        severity error;
    end procedure;
  begin
    --      a    b    y    z    w
    probar('0', '0', '0', '0', '1');
    probar('0', '1', '0', '1', '0');
    probar('1', '0', '0', '1', '0');
    probar('1', '1', '1', '0', '0');
```

Antes de tocar el diseño:

```bash
# Librería limpia, analiza diseño y testbench
rm -rf build && mkdir -p build
ghdl -a --std=08 --workdir=build puerta_and.vhd puerta_and_tb.vhd
```

```text
puerta_and_tb.vhd:15:47:error: signal "w" is not an interface name
    port map (a => a, b => b, y => y, z => z, w => w);
                                              ^
```

Cambios en el diseño:

```vhdl
    z    : out std_logic;       -- a XOR b
    w    : out std_logic        -- a NOR b
  -- …
  w <= a nor b;
```

Analiza `puerta_and.vhd` y `puerta_and_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build puerta_and.vhd puerta_and_tb.vhd
```

Elabora `puerta_and_tb`:

```bash
ghdl -e --std=08 --workdir=build puerta_and_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build puerta_and_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

```text
puerta_and_tb.vhd:38:5:@50ns:(report note): puerta_and: 4 casos OK
simulation finished @50ns
0
```

El error del paso 2 es la especificación pidiendo algo que el diseño aún no tiene: ni siquiera analiza.
En un equipo, quien escribe el testbench y quien escribe el diseño pueden ser personas distintas; el
testbench les dice a los dos qué es «terminado». Para volver al ejercicio original:
`git checkout -- ejercicios/M01-01-simular-sin-placa`.

**La regla:** primero se cambia la especificación (el testbench) y se ve fallar; después el diseño, hasta que pase.

</details>

## Errores frecuentes

| Síntoma | Causa probable | Cómo arreglarlo |
|---------|----------------|-----------------|
| `directory 'build' set by --workdir= does not exist` y `cannot create library file for work` | No existe la carpeta `build/` | `mkdir -p build` (bloque de abajo) |
| `unit "puerta_and" not found in library "work"` | Has analizado el testbench antes que el diseño | Analiza de abajo arriba, o usa `ghdl -i` + `ghdl -m` |
| `architecture "sim" of "puerta_and_tb" is obsoleted by entity "puerta_and"` | Has reanalizado el diseño y no el testbench | Reanaliza también el testbench, o usa `ghdl -m` |
| Sale `(assertion error)` pero también «4 casos OK» y `0` | Falta `--assert-level=error` en `ghdl -r` | Añade la opción: con ella, el fallo da `1` |
| `error: cannot open puerta_and.vhd` | Estás en la raíz del repositorio, no en la carpeta del ejercicio | `cd ejercicios/M01-01-simular-sin-placa` |
| Surfer no muestra los cambios que acabas de hacer | Las ondas son una grabación de la simulación anterior | Vuelve a simular con `--wave` y vuelve a abrir `wave.ghw` |
| `port is already allocated` o `Address already in use` al abrir la placa | Hay otra placa abierta en el 8080 | `Ctrl+C` en la terminal de la otra placa |

```bash
# Desde la raíz: entra en el ejercicio, crea build y analiza en el orden correcto
cd ejercicios/M01-01-simular-sin-placa
mkdir -p build
ghdl -a --std=08 --workdir=build puerta_and.vhd puerta_and_tb.vhd
```

## Conclusiones

### Qué es simular un circuito

Calcular, en un tiempo simulado, qué valor tiene cada señal de un diseño mientras un testbench le mueve
las entradas y comprueba las salidas. Con GHDL son tres fases:

```text
puerta_and.vhd    ─┐   ghdl -a                     ghdl -e                  ghdl -r
                   ├─────────────► librería work ────────────► circuito ────────────► mensajes, exit y wave.ghw
puerta_and_tb.vhd ─┘   (analizar)  (work-obj08.cf)  (elaborar)              (ejecutar)
```

### Cómo debe ser

| Requisito | En el lab |
|-----------|-----------|
| El testbench recorre todos los casos | 4 combinaciones de `a` y `b`, tabla completa |
| Cada fallo dice qué se esperaba y qué da el circuito | `se esperaba y=0 z=1, pero el circuito da y=1 z=1` |
| Un fallo termina con error | `--assert-level=error` → `exit 1` |
| El análisis va de abajo arriba | `puerta_and.vhd` antes que `puerta_and_tb.vhd` |
| El último caso se ve en las ondas | `wait for T` antes de `std.env.finish`: tramo 40–50 ns |

### Dónde se rompe y cómo lo has detectado

| Fallo | Cómo lo has visto | Qué provoca |
|-------|-------------------|-------------|
| `or` en lugar de `and` | `(assertion error)` en `a=0 b=1` y `a=1 b=0` | Un circuito que no hace lo pedido |
| Simular sin `--assert-level=error` | Errores en pantalla, «4 casos OK» y `0` | Un fallo que pasa como bueno en un script |
| Reanalizar solo el diseño | `is obsoleted by entity "puerta_and"` | No se puede elaborar |
| Analizar el testbench primero | `unit "puerta_and" not found in library "work"` | No se puede analizar |

### Cómo se perfecciona

Con un flujo que no dependa de acordarse del orden (`ghdl -i` + `ghdl -m`, o el atajo `scripts/sim.sh`),
con `--assert-level=error` siempre, y con el testbench en una batería de [regresión](../glosario/07-buenas-practicas.md#regresion) que se lance tras
cada cambio (`scripts/probar-curso.sh`, [ficha](../comandos-lab.md#probar-curso-sh)). La placa virtual y
Surfer sirven para entender; el código de salida del testbench es lo que decide.

### En una frase

> 🔑 Simular es analizar, elaborar y ejecutar un diseño contra su testbench: el testbench es la
> especificación y el código de salida, con `--assert-level=error`, es lo que dice si el circuito la cumple.
