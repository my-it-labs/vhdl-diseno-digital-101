# Lab — Decodificador de 7 segmentos

[← Página anterior](01-lab-multiplexor.md) · [Siguiente página →](03-lab-comparador-con-proceso.md)

En este lab practicas el **[decodificador](../glosario/03-combinacional.md#decodificador) como [tabla de verdad](../glosario/01-diseno-digital.md#tabla-de-verdad)**: un decodificador BCD a [7 segmentos](../glosario/03-combinacional.md#display-7-segmentos)
(`bcd7.vhd`) escrito con `with … select`, una fila por cifra, y su [testbench](../glosario/01-diseno-digital.md#testbench) con las 16 entradas posibles.
Lo verás en el display de la [placa virtual](../glosario/01-diseno-digital.md#placa-virtual) y lo romperás con un segmento mal puesto. Carpeta:
`ejercicios/M03-02-decodificador-7-segmentos/`. Al final construyes tú el decodificador hexadecimal
completo (0–F) con otra técnica: una [ROM](../glosario/03-combinacional.md#rom-constante) constante.

### Objetivo

Comprender qué es un decodificador descrito como tabla de verdad: cómo funciona, cómo debe ser, cómo se
detectan sus debilidades y cómo se mejora.

### Punto de partida

- Codespace del curso abierto, con la terminal en la raíz del repositorio.
- Ejercicio: `ejercicios/M03-02-decodificador-7-segmentos/`, con `bcd7.vhd`, `bcd7_tb.vhd` y `placa.yaml`.

Vuelve al estado de partida si has tocado algo:

```bash
git checkout -- ejercicios/M03-02-decodificador-7-segmentos
```

Entra en la carpeta:

```bash
cd ejercicios/M03-02-decodificador-7-segmentos
```

### Qué está pasando

Un **decodificador** traduce un código a otro: de un número binario a «qué líneas activo». El display de
7 segmentos de un reloj, un ascensor o un microondas tiene siete LEDs alargados (`a`…`g`); para mostrar
un `4` hay que encender `b`, `c`, `f` y `g`. El decodificador recibe la cifra en **BCD** (cada cifra
decimal en 4 bits: `0100` es 4) y saca los siete bits.

```text
      a
     ---
  f |   | b        seg = "abcdefg"   (seg(6) = a … seg(0) = g)
     -g-
  e |   | c        activo a nivel bajo: '0' enciende, '1' apaga
     ---
      d
```

| En un circuito real | En este lab |
|---------------------|-------------|
| La cifra que llega de un [contador](../glosario/04-secuencial.md#contador) o de un registro | `d`, 4 bits |
| Los siete pines del display | `seg`, en orden `abcdefg` |
| Display de ánodo común: el segmento luce cuando su pin está a 0 | Activo a nivel bajo: `"0000001"` es el 0 (todos menos `g`) |
| Valores 10 a 15, que no son cifras BCD | Display apagado, `"1111111"` |

Combinacional puro: la salida depende **solo** de la entrada de ahora. Es una tabla de verdad de 16 filas,
y `with … select` la escribe tal cual.

### 1 — Leer el testbench: la especificación

Abre [`bcd7_tb.vhd`](../../ejercicios/M03-02-decodificador-7-segmentos/bcd7_tb.vhd). La tabla
`ESPERADO` dice qué patrón tiene que salir para cada entrada; las seis últimas, con `others`, son el
display apagado:

```vhdl
  constant ESPERADO : tabla_t := (
    "0000001",   --  0
    "1001111",   --  1
    ...
    "0000100",   --  9
    others => "1111111");   -- 10..15: apagado
```

Un bucle recorre las 16 entradas (`for i in 0 to 15`), convierte cada número en un vector con
`std_logic_vector(to_unsigned(i, 4))` y compara. Si falla, el mensaje dice **qué cifra** y los dos patrones:
`cifra 9: se esperaba seg=… pero el circuito da seg=…`.

### 2 — Leer el diseño

Abre [`bcd7.vhd`](../../ejercicios/M03-02-decodificador-7-segmentos/bcd7.vhd). Cada fila de la tabla de
verdad es una línea del `with … select`:

```vhdl
  with d select seg <=
    --  abcdefg
    "0000001" when "0000",   -- 0: todos menos g
    "1001111" when "0001",   -- 1: b c
    ...
    "0000100" when "1001",   -- 9: a b c d f g
    "1111111" when others;   -- 10..15 (y 'U', 'X'...): display apagado
```

El comentario `abcdefg` encima de la columna ayuda a leer cada patrón: en el 1, solo `b` y `c` están a `0`.

### 3 — Simular

GHDL no crea la carpeta de trabajo:

```bash
mkdir -p build
```

Analiza el diseño y después el testbench:

```bash
ghdl -a --std=08 --workdir=build bcd7.vhd bcd7_tb.vhd
```

Elabora el testbench:

```bash
ghdl -e --std=08 --workdir=build bcd7_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build bcd7_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

Fichas: [`ghdl -a`](../comandos-lab.md#ghdl-a) · [`ghdl -e`](../comandos-lab.md#ghdl-e) · [`ghdl -r`](../comandos-lab.md#ghdl-r).

**Resultado esperado:**

```text
bcd7_tb.vhd:55:5:@170ns:(report note): bcd7: 16 casos OK
simulation finished @170ns
0
```

Dieciséis casos de 10 ns y el `wait for T` final: 170 ns.

### 4 — Ver las ondas en Surfer

Abre `build/wave.ghw` ([cómo](../surfer.md#abrir)) y añade `d` y `seg` desde `bcd7_tb`
([añadir señales](../surfer.md#anadir-senales)). Pon `d` en **Unsigned** y `seg` en **Binary**
([formato](../surfer.md#formato-bus)).

- Cada 10 ns `d` sube una unidad y `seg` cambia de patrón.
- Haz clic en la zona de ondas a 45 ns ([cursor](../surfer.md#cursores)): `d = 4` y `seg = 1001100`.
  Los ceros están en `b`, `c`, `f`, `g`: un 4.
- De 100 ns en adelante (`d` de 10 a 15), `seg` se queda en `1111111`: apagado.

```bash
# Abre las ondas desde la terminal
code build/wave.ghw
```

### 5 — Romper: un segmento mal en una cifra

Los errores de un decodificador no son de sintaxis: son **un bit mal en una fila**. Con el material
original del curso pasó de verdad: la tabla de un decodificador hexadecimal se quedó a medias y con
patrones equivocados. Aquí vas a provocar uno. En `bcd7.vhd`, cambia la fila del 9 por esta, que olvida
el segmento `d` (la «cola» de abajo):

```vhdl
    "0001100" when "1001",   -- 9: a b c f g   (sin la «cola» d)
```

Reanaliza diseño y testbench, elabora y simula:

```bash
ghdl -a --std=08 --workdir=build bcd7.vhd bcd7_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build bcd7_tb
```

```bash
ghdl -r --std=08 --workdir=build bcd7_tb --assert-level=error
echo $?
```

**Resultado esperado:**

```text
bcd7_tb.vhd:41:9:@100ns:(assertion error): cifra 9: se esperaba seg=0000100, pero el circuito da seg=0001100
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

El mensaje dice la cifra y los dos patrones. Compáralos bit a bit: difieren en la cuarta posición
empezando por la izquierda, que es `d`. **El testbench es la especificación**: no se cambia `ESPERADO`
para que pase, se arregla la fila. Pero antes, míralo en la placa (paso 6).

### 6 — Míralo en la placa virtual (roto y arreglado)

Arranca la placa con el 9 todavía roto.

```bash
# Desde la raíz del repositorio  (ficha: ../comandos-lab.md#placa-sh)
cd ../..
scripts/placa.sh ejercicios/M03-02-decodificador-7-segmentos
```

**Resultado esperado** (última línea):

```text
     0.00ns INFO     cocotb.bcd7                        Placa virtual de 'bcd7' en http://localhost:8080  (Ctrl+C para parar)
```

Abre la página ([cómo](../placa-virtual.md#arrancar)). En **ENTRADAS** pon `d = 9` (`1001`). En
**SALIDAS**, el display muestra un 9 **sin la raya de abajo** y los LEDs, `0001100` (12 en decimal).
Muchos displays dibujan así el 9: a simple vista, parece correcto. Eso es lo que el testbench evita.

Para la placa con `Ctrl+C`, deja la fila como estaba y vuelve a arrancarla:

```bash
# Vuelve al diseño original y arranca la placa otra vez
git checkout -- ejercicios/M03-02-decodificador-7-segmentos/bcd7.vhd
scripts/placa.sh ejercicios/M03-02-decodificador-7-segmentos
```

Con `d = 9`, el display muestra el 9 con su cola y los LEDs, `0000100` (4). Con `d = 10` (`1010`),
el display se apaga y los LEDs marcan `1111111` (127). La placa enseña; el testbench con `assert`
garantiza.

Así se ve con el diseño original y `d = 7` (`0111`): `seg = 0001111` (15), activo bajo, y el osciloscopio
con los valores que has ido poniendo:

![Placa de bcd7 con d = 7: el display muestra un 7, seg vale 15 y el osciloscopio guarda d = 0, 4, 6, 7](../img/M03-02-placa-7.png)

## Comprueba tu entendimiento

**El testbench señala la cifra**
Cambia en `bcd7.vhd` la fila del 1 por `"1001110"` (enciendes también `g`) y simula.
→ Falla con `cifra 1: se esperaba seg=1001111, pero el circuito da seg=1001110`, a 20 ns. Deshazlo.

**Las entradas que no son cifras**
En la placa, recorre `d` de 10 a 15.
→ El display está apagado en los seis y los LEDs marcan 127.

## Investiga

**¿Qué circuito sale de una tabla?** Sintetiza `bcd7` y cuenta sus celdas
([ficha](../comandos-lab.md#ghdl-synth)).

```bash
# En ejercicios/M03-02-decodificador-7-segmentos, con el diseño ya analizado
ghdl --synth --std=08 --workdir=build --out=verilog bcd7 > build/bcd7.v
yosys -q -p "read_verilog build/bcd7.v; proc; opt; clean -purge; show -format svg -prefix build/bcd7 bcd7"
yosys -p "read_verilog build/bcd7.v; proc; opt; clean -purge; stat" | grep -A4 "Number of cells"
```

**Resultado esperado:**

```text
   Number of cells:                 21
     $eq                            19
     $logic_not                      1
     $pmux                           1
```

Un `with … select` es un [multiplexor](../glosario/03-combinacional.md#multiplexor): el `$pmux` elige entre los diez patrones (constantes) y el de
«apagado», y los `$eq` comparan `d` con cada fila. Es el mismo tipo de celda que el `mux4_sel` del lab
del multiplexor: un decodificador **es** un multiplexor de constantes. Abre `build/bcd7.svg` para verlo.

## Constrúyelo tú: tu propio decodificador hexadecimal

**Qué está pasando:** `bcd7` cubre de 0 a 9 con un `with … select` de once líneas. Un display de una
calculadora en hexadecimal necesita los 16 valores: 0–9 y `A b C d E F` (la `b` y la `d` en minúscula
para no confundirlas con el 8 y el 0). Lo vas a escribir con **otra técnica**: una **ROM**, una tabla
constante de 16 filas que se lee con `d` como índice. Decides tú la forma de la tabla, y verás que la
herramienta de [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) la reconoce como memoria.

**Cómo se trabaja en cada paso:**

1. Lees para qué es el paso y qué hace el bloque.
2. Copias el bloque y lo pegas en el fichero, **debajo del comentario de ese paso** (`-- --- PASO N …`), en lugar de la línea `-- (pega aquí el bloque del paso N)`.
3. Guardas y vuelves a simular con los mismos comandos. La salida cambia paso a paso: cada vez fallan menos casos.

### 1 — Abrir el esqueleto y simularlo tal cual

**Para qué:** ver que el esqueleto compila y qué exige el testbench.

**Qué ocurre:** abres [`construye/M03-02-decodificador-7-segmentos/hex7.vhd`](../../construye/M03-02-decodificador-7-segmentos/hex7.vhd).
Tiene la entidad completa, `use ieee.numeric_std.all` y dos huecos: uno en la zona de declaraciones para
la tabla y otro después de `begin` para leerla. El testbench
[`hex7_tb.vhd`](../../construye/M03-02-decodificador-7-segmentos/hex7_tb.vhd) prueba los 16 valores y
dice cómo se ve cada uno (`«A»`, `«b»`…). Simulas sin tocar nada.

Desde la raíz del repositorio:

```bash
cd construye/M03-02-decodificador-7-segmentos
mkdir -p build
```

Analiza `hex7.vhd` y `hex7_tb.vhd`:

```bash
ghdl -a --std=08 --workdir=build hex7.vhd hex7_tb.vhd
```

Elabora `hex7_tb`:

```bash
ghdl -e --std=08 --workdir=build hex7_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build hex7_tb --assert-level=error --wave=build/wave.ghw
```

**Resultado esperado:**

```text
hex7_tb.vhd:33:7:@10ns:(assertion error): d=0 («0»): se esperaba seg=0000001, pero el circuito da seg=UUUUUUU
ghdl:error: assertion failed
ghdl:error: simulation failed
exit=1
```

**Cómo se lee:** `seg` está sin asignar (`UUUUUUU`) y el primer valor ya falla.

### 2 — La tabla (ROM) de 16 filas

**Para qué:** guardar los 16 patrones en una constante: una tabla que el circuito «lee» como una memoria
de solo lectura.

**Qué ocurre:** pegas un tipo nuevo (un array de 16 vectores de 7 bits) y la constante con sus 16 filas,
en la zona de declaraciones.

Pega debajo de `-- --- PASO 2`:

```vhdl
  -- Un tipo «tabla de 16 filas de 7 bits» y la tabla, constante: una ROM
  type tabla_t is array (0 to 15) of std_logic_vector(6 downto 0);
  constant TABLA : tabla_t := (
  --  abcdefg
    "0000001",   -- 0
    "1001111",   -- 1
    "0010010",   -- 2
    "0000110",   -- 3
    "1001100",   -- 4
    "0100100",   -- 5
    "0100000",   -- 6
    "0001111",   -- 7
    "0000000",   -- 8
    "0000100",   -- 9
    "0001000",   -- A: a b c e f g
    "1100000",   -- b: c d e f g
    "0110001",   -- C: a d e f
    "1000010",   -- d: b c d e g
    "0110000",   -- E: a d e f g
    "0111000");  -- F: a e f g
```

**Resultado esperado** (igual que antes):

```text
hex7_tb.vhd:33:7:@10ns:(assertion error): d=0 («0»): se esperaba seg=0000001, pero el circuito da seg=UUUUUUU
ghdl:error: assertion failed
ghdl:error: simulation failed
exit=1
```

**Cómo se lee:** la tabla existe, pero nadie la lee: `seg` sigue sin conectar. La posición de cada fila
es su índice: la primera es la 0 y la última, la 15 (`F`).

### 3 — Leer la fila `d` de la tabla

**Para qué:** conectar `seg` a la fila de la tabla que indica `d`.

**Qué ocurre:** pegas una [asignación concurrente](../glosario/02-lenguaje-vhdl.md#asignacion-concurrente) después de `begin`.

Pega debajo de `-- --- PASO 3`:

```vhdl
  -- d es un vector de bits: unsigned(d) lo lee como número y to_integer lo pasa a índice
  seg <= TABLA(to_integer(unsigned(d)));
```

**Resultado esperado:**

```text
hex7_tb.vhd:41:5:@170ns:(report note): hex7: 16 casos OK
simulation finished @170ns
exit=0
```

**Cómo se lee:** una sola línea sustituye a las 17 de un `with … select`. Un `std_logic_vector` no es un
número (solo son bits); `unsigned(d)` dice «léelo como número [sin signo](../glosario/02-lenguaje-vhdl.md#unsigned-signed)» y `to_integer` lo convierte en
el índice de la tabla. Si quieres verlo en la placa, la carpeta trae su `placa.yaml`:
`scripts/placa.sh construye/M03-02-decodificador-7-segmentos` desde la raíz.

### 4 — Decide tú: ¿hace falta `numeric_std`?

**Para qué:** reconocer el error que sale cuando falta la [librería](../glosario/01-diseno-digital.md#libreria-work) de los números.

**Qué ocurre:** predice qué pasará y comenta la línea `use ieee.numeric_std.all;` (pon `-- ` delante).
Analiza.

**Resultado esperado:**

```text
hex7.vhd:55:16:error: no declaration for "to_integer"
  seg <= TABLA(to_integer(unsigned(d)));
               ^
exit=1
```

**Cómo se lee:** `to_integer` y `unsigned` viven en `ieee.numeric_std`. Sin el `use`, no existen:
«no declaration». Es un olvido muy frecuente; el mensaje apunta a la columna exacta. Vuelve a dejar la línea.

### 5 — Decide tú: ¿y si la tabla se queda a medias?

**Para qué:** ver qué pasa con un decodificador hexadecimal que solo sabe las cifras (el error real del
material original).

**Qué ocurre:** predice qué valor fallará primero. Sustituye las seis filas de `A` a `F` por una sola,
`others => "1111111");   -- A..F: ya los haré...`, y simula.

**Resultado esperado:**

```text
hex7_tb.vhd:33:7:@110ns:(assertion error): d=10 («A»): se esperaba seg=0001000, pero el circuito da seg=1111111
ghdl:error: assertion failed
ghdl:error: simulation failed
exit=1
```

**Cómo se lee:** con `others`, la tabla compila aunque tenga 10 filas escritas: las que faltan quedan
en «apagado». Lo que has escrito es `bcd7`, no `hex7`. El testbench lo dice en cuanto llega a la `A`, a
110 ns. Vuelve a poner las seis filas.

## Reto

### 1 — Un guion para lo que no es una cifra

**La situación:** el display de `bcd7` se apaga con las entradas de 10 a 15. Quien lo usa en un panel
dice que un display apagado parece una avería; prefiere un **guion** (solo el segmento `g`) para indicar
«esto no es una cifra». Un compañero propone cambiar el diseño directamente.

**Qué haces:**

1. En `ejercicios/M03-02-decodificador-7-segmentos/bcd7_tb.vhd`, cambia la especificación: las entradas
   10 a 15 esperan el guion. Cambia también el texto del mensaje.
2. Simula **sin tocar el diseño** y comprueba que falla.
3. Cambia `bcd7.vhd` y simula de nuevo.

**Pistas:** activo a nivel bajo, el guion es el patrón con un único `0`, en la posición de `g` (la última).
En los dos ficheros basta con cambiar la línea del `others`.

**Lo que buscas:** en el punto 2, un fallo en la entrada 10; en el punto 3, `bcd7: 16 casos OK`.

<details>
<summary>Ver solución</summary>

En el testbench:

```vhdl
    others => "1111110");   -- 10..15: un guion (solo g)
```

Sin cambiar el diseño:

```text
bcd7_tb.vhd:46:9:@110ns:(assertion error): entrada 10 (no es una cifra): se esperaba un guion seg=1111110, pero el circuito da seg=1111111
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

En el diseño:

```vhdl
    "1111110" when others;   -- 10..15: un guion (solo g) para avisar de que no es una cifra
```

```text
bcd7_tb.vhd:55:5:@170ns:(report note): bcd7: 16 casos OK
simulation finished @170ns
0
```

En la placa, con `d = 12`, el display muestra un guion en el centro. Ojo: con `others` también caen ahí
`'U'` y `'X'`; en un circuito real, un guion al arrancar puede ser la pista de que la entrada aún no
tiene valor. **La regla:** las entradas «que no deberían llegar» también son parte de la especificación;
decide qué hacen y pruébalas.

</details>

## Errores frecuentes

| Síntoma | Causa probable | Cómo arreglarlo |
|---------|----------------|-----------------|
| Un dígito se ve «casi bien» en la placa y el testbench falla | Un bit mal en una fila de la tabla | Compara bit a bit los dos patrones del mensaje: `abcdefg` |
| Todos los dígitos salen «en negativo» (encendido lo que debería estar apagado) | Has escrito la tabla en activo alto | Activo a nivel bajo: `0` enciende |
| El display muestra el número al revés de segmentos | Orden de bits cambiado: `seg(0)` como `a` | `seg(6) = a`, …, `seg(0) = g` |
| `error: missing choice(s)` | Falta el `when others` | Añádelo como última fila |
| `error: no declaration for "to_integer"` | Falta `use ieee.numeric_std.all;` | Añádelo debajo de `std_logic_1164` |
| `error: incorrect number of elements` en la constante | Falta o sobra una fila en la tabla | 16 filas exactas, o `others => …` al final |

```bash
# Vuelve al estado de partida del ejercicio
git checkout -- ejercicios/M03-02-decodificador-7-segmentos
```

## Conclusiones

### Qué es un decodificador

Un [circuito combinacional](../glosario/01-diseno-digital.md#combinacional-secuencial) que traduce un código a otro. Aquí, de una cifra BCD (4 bits) a los siete
segmentos de un display. Es una **tabla de verdad**: con `with … select` cada fila es una línea; con una
ROM, cada fila es un elemento de una constante.

```text
d (4 bits) ──▶ [ tabla de 16 filas ] ──▶ seg (7 bits, abcdefg, activo bajo)
                 with…select → $pmux        ROM constante → memoria ($memrd)
```

### Cómo debe ser

| Requisito | En el lab |
|-----------|-----------|
| Una fila por cada valor de la entrada, también los que no son cifras | 0–9 con su patrón, 10–15 apagado |
| Convención de salida clara y documentada | `"abcdefg"`, activo bajo, comentario `abcdefg` sobre la columna |
| Probado con **todas** las entradas | 16 casos, con la cifra en el mensaje |
| Mensajes con esperado y obtenido | `cifra 9: se esperaba seg=0000100, pero el circuito da seg=0001100` |

### Dónde se rompe y cómo lo has detectado

| Fallo | Cómo lo has visto | Qué provoca |
|-------|-------------------|-------------|
| Un segmento mal en una fila | `cifra 9: … da seg=0001100`, y en la placa un 9 sin cola | Un dígito que «parece» bien |
| Tabla a medias con `others` | `d=10 («A»): … da seg=1111111` | Compila; el fallo solo lo ve el testbench |
| Falta `numeric_std` | `no declaration for "to_integer"` | No compila |

### Cómo se perfecciona

Escribiendo la tabla una sola vez y con comentarios que se puedan comprobar (`abcdefg`); probando las 16
entradas, no solo las «normales»; usando una ROM constante cuando la tabla crece (se lee con un índice y
la síntesis la reconoce: `found ROM "n5", width: 7 bits, depth: 16`); y decidiendo qué hace el circuito
con las entradas inválidas.

### En una frase

> 🔑 Un decodificador es una tabla de verdad: el lenguaje la escribe en una línea por fila, y solo el
> testbench que recorre todas las filas garantiza que ninguna tiene un bit cambiado.
