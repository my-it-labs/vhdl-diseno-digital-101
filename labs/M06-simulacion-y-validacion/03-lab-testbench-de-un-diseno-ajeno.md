# Lab — Testbench de un diseño ajeno

[← Página anterior](02-lab-medir-tiempos.md) · [Siguiente página →](../M07-buenas-practicas/README.md)

En este lab practicas el **[testbench](../glosario/01-diseno-digital.md#testbench) desde una especificación**: escribes desde cero el testbench de un
diseño que te entrega otro equipo, un detector de paridad de 8 bits (`ejercicios/M06-03-testbench-de-un-diseno-ajeno/`).
Lo tratas como una **[caja negra](../glosario/06-simulacion.md#caja-negra)**: lees lo que promete, decides qué casos probar, escribes el testbench paso
a paso y dejas que él encuentre el error escondido. Solo entonces miras el código y lo arreglas.

### Objetivo

Comprender qué es escribir un testbench desde una especificación para detectar errores en un diseño ajeno:
cómo funciona, cómo debe ser, cómo se detectan sus debilidades y cómo se mejora.

### Punto de partida

- Codespace del curso abierto (terminal en `/workspaces/vhdl-diseno-digital-101`).
- Ejercicio: `ejercicios/M06-03-testbench-de-un-diseno-ajeno/`, con el diseño `paridad8.vhd` (tal como te lo
  entregan), un esqueleto mínimo de testbench `paridad8_tb.vhd` que tú completas y `placa.yaml`.
- En `solucion/` están el testbench completo y el diseño corregido: no los abras hasta el final.

Desde la raíz del repositorio: deja la carpeta como viene en el curso.

```bash
git checkout -- ejercicios/M06-03-testbench-de-un-diseno-ajeno
```

Entra en la carpeta del ejercicio:

```bash
cd ejercicios/M06-03-testbench-de-un-diseno-ajeno
```

### Qué está pasando

En un proyecto real casi nunca pruebas solo tus diseños: integras bloques de otro equipo, de un proveedor
o de una versión anterior. Llegan con una **especificación** (qué entradas, qué salidas, qué deben valer) y
con la promesa de que funcionan. Tu testbench es lo que convierte esa promesa en algo comprobado.

El bloque de hoy es un **detector de paridad**: dice si un byte tiene un número par o impar de bits a `'1'`.
Se usa para detectar errores de transmisión: el emisor añade un bit de paridad y el receptor comprueba que
cuadra; si un bit se ha corrompido por el camino, la paridad cambia.

| En un proyecto real | En este lab |
|---------------------|-------------|
| La hoja de especificación del bloque | La cabecera de `paridad8.vhd` |
| El bloque de otro equipo, que no has escrito | La `architecture` de `paridad8.vhd`, que no lees hasta el final |
| Las pruebas de aceptación antes de integrarlo | Tu `paridad8_tb.vhd` |
| El informe de fallos al otro equipo | El mensaje del `assert`: qué byte, qué se esperaba, qué da |

La regla del lab: **caja negra**. El testbench se escribe desde la especificación, no desde el código. Si
lees el código primero, acabas probando lo que el diseño hace, no lo que debe hacer.

### 1 — Leer la especificación

Abre [`paridad8.vhd`](../../ejercicios/M06-03-testbench-de-un-diseno-ajeno/paridad8.vhd) y lee **solo la
cabecera**, hasta la línea `library ieee;`:

```vhdl
-- ESPECIFICACIÓN (lo que el equipo promete):
--   Entrada:  d     : std_logic_vector(7 downto 0)  -- un byte cualquiera, 0..255
--   Salidas:  par   : std_logic   -- '1' si el número de bits a '1' de d es PAR (0, 2, 4, 6 u 8)
--             impar : std_logic   -- '1' si el número de bits a '1' de d es IMPAR (1, 3, 5 o 7)
--   En todo momento vale '1' exactamente una de las dos salidas.
--   Ejemplos:  d = 00000000 -> 0 unos -> par = 1, impar = 0
--              d = 00000111 -> 3 unos -> par = 0, impar = 1
--              d = 00011000 -> 2 unos -> par = 1, impar = 0
```

De aquí sale todo lo que vas a comprobar:

| La especificación dice | Lo que comprobará tu testbench |
|------------------------|--------------------------------|
| `d` es un byte cualquiera, 0..255 | Que funcione con **cualquier** byte: caben los 256 |
| `par = '1'` si hay 0, 2, 4, 6 u 8 unos | `par` contra un modelo que cuenta unos |
| Exactamente una de las dos salidas a `'1'` | `impar = not par` en cada caso |
| Tres ejemplos | Los tres primeros casos, tal cual |

### 2 — Decidir los casos

Antes de escribir código, decides qué casos merecen la pena y por qué:

| Grupo | Casos | Por qué |
|-------|-------|---------|
| Ejemplos de la especificación | `00000000`, `00000111`, `00011000` | Si estos fallan, el equipo no cumple ni lo que escribió |
| [Esquinas](../glosario/06-simulacion.md#caso-limite): un solo 1 en cada posición | `00000001`, `00000010` … `10000000` | Cada bit, solo, tiene que cambiar la paridad: comprueba que **los 8 bits** cuentan |
| Esquina: todos a 1 | `11111111` | El máximo de unos (8, par) |
| [Barrido exhaustivo](../glosario/01-diseno-digital.md#barrido-exhaustivo) | Los 256 bytes | Caben: 256 casos × 10 ns = 2,56 µs simulados |
| [Cobertura](../glosario/06-simulacion.md#cobertura) | 3 + 9 + 256 = 268 | Que el testbench pruebe lo que promete |

### 3 — Simular el esqueleto tal cual

Abre [`paridad8_tb.vhd`](../../ejercicios/M06-03-testbench-de-un-diseno-ajeno/paridad8_tb.vhd). Trae la
entidad sin puertos, las señales, la [instancia](../glosario/07-buenas-practicas.md#instancia) del diseño y un proceso con un [contador](../glosario/04-secuencial.md#contador) `casos` y dos marcas
donde irá tu código: `-- DECLARACIONES: …` (procedimientos, funciones y [variables](../glosario/03-combinacional.md#variable), antes del `begin` del
proceso) y `-- CASOS: …` (los casos, después del `begin`). Simúlalo sin tocar nada.

GHDL no crea la carpeta de trabajo:

```bash
mkdir -p build
```

El diseño primero, el testbench después:

```bash
ghdl -a --std=08 --workdir=build paridad8.vhd paridad8_tb.vhd
```

Elabora `paridad8_tb`:

```bash
ghdl -e --std=08 --workdir=build paridad8_tb
```

Simula: para con error si un assert falla y graba las ondas.

```bash
ghdl -r --std=08 --workdir=build paridad8_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

Fichas: [`ghdl -a`](../comandos-lab.md#ghdl-a) · [`ghdl -e`](../comandos-lab.md#ghdl-e) · [`ghdl -r`](../comandos-lab.md#ghdl-r)

**Resultado esperado:**

```text
paridad8_tb.vhd:36:5:@10ns:(report note): paridad8: 0 casos OK
simulation finished @10ns
0
```

**Cómo se lee:** «OK» y código 0, sin haber probado nada. Un testbench que pasa no dice nada por sí solo:
hay que saber **qué** prueba. Eso lo arreglarás al final con la cobertura.

### 4 — El procedimiento `probar` y los ejemplos

Primero la herramienta: un procedimiento que aplica un byte, espera, comprueba las dos salidas y cuenta el
caso. Su mensaje dice qué byte, qué se esperaba y qué da el circuito. Pégalo debajo de la línea
`-- DECLARACIONES: aquí van tus procedimientos, funciones y variables`:

```vhdl
    -- Aplica un byte, espera y compara par e impar con lo esperado; cuenta el caso
    procedure probar(vd : std_logic_vector(7 downto 0); epar : std_logic) is
    begin
      d <= vd;
      wait for T;               -- el tiempo solo avanza con wait
      assert par = epar and impar = not epar
        report "d=" & to_string(vd) & ": se esperaba par=" & to_string(epar) & " impar=" & to_string(not epar)
             & ", pero el circuito da par=" & to_string(par) & " impar=" & to_string(impar)
        severity error;
      casos := casos + 1;
    end procedure;
```

Después, los tres ejemplos de la especificación. Pégalos debajo de la línea `-- CASOS: aquí van tus casos de prueba`:

```vhdl
    -- Los ejemplos de la especificación
    --       d          par
    probar("00000000", '1');    -- 0 unos
    probar("00000111", '0');    -- 3 unos
    probar("00011000", '1');    -- 2 unos
```

Reanaliza el testbench (el diseño no ha cambiado, pero no pasa nada por repetirlo) y simula:

```bash
ghdl -a --std=08 --workdir=build paridad8.vhd paridad8_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build paridad8_tb
```

```bash
ghdl -r --std=08 --workdir=build paridad8_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
paridad8_tb.vhd:54:5:@40ns:(report note): paridad8: 3 casos OK
simulation finished @40ns
0
```

**Cómo se lee:** los tres ejemplos pasan. Con esto, muchos darían el bloque por bueno. ¿Te fías?

### 5 — Las esquinas

Ahora los casos que eligen un ingeniero desconfiado: un solo 1 en cada una de las 8 posiciones (cada uno
tiene 1 uno, impar, así que `par = '0'`) y todos a 1 (8 unos, par). Pégalos debajo de los ejemplos:

```vhdl
    -- Esquinas: un solo 1 en cada posición (1 uno -> impar) y todos a 1 (8 unos -> par)
    probar("00000001", '0');
    probar("00000010", '0');
    probar("00000100", '0');
    probar("00001000", '0');
    probar("00010000", '0');
    probar("00100000", '0');
    probar("01000000", '0');
    probar("10000000", '0');
    probar("11111111", '1');
    report "dirigidos: " & to_string(casos) & " casos";
```

Reanaliza y simula:

```bash
ghdl -a --std=08 --workdir=build paridad8.vhd paridad8_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build paridad8_tb
```

```bash
ghdl -r --std=08 --workdir=build paridad8_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
paridad8_tb.vhd:36:7:@110ns:(assertion error): d=10000000: se esperaba par=0 impar=1, pero el circuito da par=1 impar=0
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** tu testbench ha encontrado un fallo en el 11.º caso (`@110ns`): con `d = 10000000` hay un
uno, así que `par` debería valer 0, y el circuito da 1. Los siete casos anteriores, con el 1 en las
posiciones 0 a 6, han pasado. Sospechoso: el único bit que «no cuenta» es `d(7)`. Todavía no mires el código:
primero confirmas la sospecha con más datos.

### 6 — Modelo de referencia y barrido exhaustivo

Un caso no basta para acusar a nadie. Con un **[modelo de referencia](../glosario/06-simulacion.md#modelo-de-referencia)** (una función que cuenta los unos de
otra manera que el diseño) puedes probar los 256 bytes. Pega esto debajo del procedimiento `probar`, en la
zona de declaraciones:

```vhdl
    -- Modelo de referencia: cuenta los bits a '1' (otra forma de calcularlo, no la del diseño)
    function unos(v : std_logic_vector) return natural is
      variable n : natural := 0;
    begin
      for i in v'range loop     -- v'range = los índices de v, sean cuantos sean
        if v(i) = '1' then
          n := n + 1;
        end if;
      end loop;
      return n;
    end function;

    variable v    : std_logic_vector(7 downto 0);   -- byte del barrido
    variable epar : std_logic;                      -- par esperado según el modelo
```

Y el barrido, debajo de las esquinas:

```vhdl
    -- Barrido exhaustivo: los 256 bytes contra el modelo de referencia
    for n in 0 to 255 loop
      v := std_logic_vector(to_unsigned(n, 8));     -- entero -> bits
      epar := '1' when unos(v) mod 2 = 0 else '0';   -- par si el número de unos es par
      probar(v, epar);
    end loop;
    report "barrido exhaustivo: 256 casos";
```

Con `--assert-level=error` la simulación pararía otra vez en `10000000`, en las esquinas. Para
**diagnosticar** quieres ver todos los fallos: simula sin la opción, guarda la salida en un fichero y
cuenta con `grep`.

Reanaliza y elabora:

```bash
ghdl -a --std=08 --workdir=build paridad8.vhd paridad8_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build paridad8_tb
```

Simula SIN `--assert-level=error` (para ver todos los fallos) y guarda la salida:

```bash
ghdl -r --std=08 --workdir=build paridad8_tb > build/salida.txt
```

¿Cuántos fallos hay?

```bash
grep -c "assertion error" build/salida.txt
```

Los primeros fallos:

```bash
grep "assertion error" build/salida.txt | head -6
```

¿Cuántos fallos tienen d(7) = 0? (el byte empieza por 0)

```bash
grep "assertion error" build/salida.txt | grep -c "d=0"
```

**Resultado esperado:**

```text
130
paridad8_tb.vhd:36:7:@110ns:(assertion error): d=10000000: se esperaba par=0 impar=1, pero el circuito da par=1 impar=0
paridad8_tb.vhd:36:7:@120ns:(assertion error): d=11111111: se esperaba par=1 impar=0, pero el circuito da par=0 impar=1
paridad8_tb.vhd:36:7:@1410ns:(assertion error): d=10000000: se esperaba par=0 impar=1, pero el circuito da par=1 impar=0
paridad8_tb.vhd:36:7:@1420ns:(assertion error): d=10000001: se esperaba par=1 impar=0, pero el circuito da par=0 impar=1
paridad8_tb.vhd:36:7:@1430ns:(assertion error): d=10000010: se esperaba par=1 impar=0, pero el circuito da par=0 impar=1
paridad8_tb.vhd:36:7:@1440ns:(assertion error): d=10000011: se esperaba par=0 impar=1, pero el circuito da par=1 impar=0
0
```

**Cómo se lee:**

| Dato | Qué dice |
|------|----------|
| 130 fallos | 2 de las esquinas (`10000000` y `11111111`) y 128 del barrido |
| El barrido no falla hasta `@1410ns` | Los bytes 0..127 (con `d(7) = 0`) pasan todos; el primero que falla es el 128, `10000000` |
| 128 fallos en el barrido | Fallan **todos** los bytes con `d(7) = 1`, y solo esos |
| 0 fallos con `d=0…` | Ningún byte con `d(7) = 0` falla |

Conclusión, sin haber leído el código: **el diseño ignora `d(7)`**. Con `d(7) = 1` la paridad sale al revés
porque ese uno no se cuenta. Cada salida invertida también cumple «exactamente una a `'1'`», por eso
`impar` falla a la vez que `par`.

### 7 — La cobertura

Para que tu testbench no pueda volver a pasar «sin probar nada», añade la comprobación de cobertura debajo
del barrido, justo antes del `wait for T;` final:

```vhdl
    -- Cobertura: 3 ejemplos + 9 esquinas + 256 del barrido
    assert casos = 3 + 9 + 256
      report "se esperaban " & to_string(3 + 9 + 256) & " casos y se han probado " & to_string(casos)
      severity error;
```

Tu testbench ya está completo. Simúlalo como se simula para **garantizar**, contra el diseño tal como te lo
entregaron.

Reanaliza y simula con `--assert-level=error`:

```bash
ghdl -a --std=08 --workdir=build paridad8.vhd paridad8_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build paridad8_tb
```

```bash
ghdl -r --std=08 --workdir=build paridad8_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
paridad8_tb.vhd:36:7:@110ns:(assertion error): d=10000000: se esperaba par=0 impar=1, pero el circuito da par=1 impar=0
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** es la salida del testbench completo contra el diseño con error: código 1, y el primer
mensaje ya es un informe de fallo que puedes enviar al otro equipo: «con `10000000` dais `par=1`, la
especificación dice `par=0`; fallan los 128 bytes con `d(7) = 1`».

### 8 — Ahora sí: mirar el código y arreglarlo

Con el fallo localizado en `d(7)`, abre la `architecture` de `paridad8.vhd`:

```vhdl
  calcular: process (d)
    variable x : std_logic;
  begin
    x := '0';
    for i in 0 to 6 loop        -- recorre los bits de d
      x := x xor d(i);
    end loop;
    impar <= x;
    par   <= not x;
  end process calcular;
```

El bucle va de 0 a 6: siete vueltas para un byte de ocho bits. Es un error de uno en el límite del bucle, y
el comentario «recorre los bits de d» lo disimula. El esquema lo confirma: la [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) de este diseño
(con [`ghdl --synth`](../comandos-lab.md#ghdl-synth)) encadena XOR con `d[0]` … `d[6]` y `d[7]` no aparece
en ningún sitio.

Arréglalo en el diseño (no en el testbench):

```vhdl
    for i in 0 to 7 loop        -- recorre los 8 bits de d
```

Reanaliza el diseño corregido y el testbench, y simula:

```bash
ghdl -a --std=08 --workdir=build paridad8.vhd paridad8_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build paridad8_tb
```

```bash
ghdl -r --std=08 --workdir=build paridad8_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
paridad8_tb.vhd:78:5:@120ns:(report note): dirigidos: 12 casos
paridad8_tb.vhd:86:5:@2680ns:(report note): barrido exhaustivo: 256 casos
paridad8_tb.vhd:94:5:@2690ns:(report note): paridad8: 268 casos OK
simulation finished @2690ns
0
```

**Cómo se lee:** 12 [dirigidos](../glosario/06-simulacion.md#caso-dirigido), 256 del barrido, 268 en total como promete la cobertura, y código 0. Ahora el
«OK» sí significa algo. Tu testbench y el diseño corregido son los de [`solucion/`](../../ejercicios/M06-03-testbench-de-un-diseno-ajeno/solucion/paridad8_tb.vhd)
(el diseño, en [`solucion/paridad8.vhd`](../../ejercicios/M06-03-testbench-de-un-diseno-ajeno/solucion/paridad8.vhd)).

> [!IMPORTANT]
> **El testbench es la especificación: se arregla el diseño, no el test.** Si el diseño no fuera tuyo, el
> arreglo lo haría el otro equipo; tu testbench es la prueba de que hace falta y la forma de comprobar que
> lo han hecho.

### 9 — Míralo en la placa

Pasa el testbench → míralo en la [placa virtual](../placa-virtual.md):

```bash
# Vuelve a la raíz y monta el detector en la placa (puerto 8080)
cd /workspaces/vhdl-diseno-digital-101
scripts/placa.sh ejercicios/M06-03-testbench-de-un-diseno-ajeno
```

Ficha: [`scripts/placa.sh`](../comandos-lab.md#placa-sh)

**Resultado esperado** (última línea; Codespaces abre la página, o búscala en **PUERTOS** (PORTS) → 8080 → **Abrir en el navegador**):

```text
     0.00ns INFO     cocotb.paridad8                    Placa virtual de 'paridad8' en http://localhost:8080  (Ctrl+C para parar)
```

En **ENTRADAS** hay 8 interruptores para `d`. Con el diseño corregido: sube solo el de más peso
(`d = 128`): en **SALIDAS** se enciende `impar` y se apaga `par`. Sube los 8 (`d = 255`): se enciende `par`.
Con el diseño original, esos dos casos salían al revés (`d = 128` daba `par = 1`), y en cambio `d = 7` o
`d = 24` salían bien: en la placa solo ves el error si se te ocurre tocar el interruptor de `d(7)`. La placa
enseña; el testbench con `assert` garantiza. Para pararla, `Ctrl+C`, y vuelve a la carpeta:

```bash
# Vuelve a la carpeta del ejercicio
cd ejercicios/M06-03-testbench-de-un-diseno-ajeno
```

## Comprueba tu entendimiento

**Por qué el esqueleto decía «OK»**
Simula el esqueleto sin tus casos y después con la cobertura.
→ Sin casos: «0 casos OK» y código 0; con la cobertura, un testbench sin casos falla con «se han probado 0».

**Qué bit fallaba y cómo lo sabías**
Busca en `build/salida.txt` del paso 6 el primer fallo del barrido y su instante.
→ `d=10000000` en `@1410ns`: el byte 128, el primero con `d(7) = 1`; todos los anteriores pasan.

**Qué parte del testbench dio con el error**
Quita del testbench las esquinas (deja ejemplos y barrido) y simula con `--assert-level=error`.
→ Sigue fallando con `d=10000000`, ahora en el barrido (`@1320ns`): los ejemplos de la especificación no lo veían; las esquinas y el barrido, sí.

## Investiga

**¿Y si el error fuera otro?** Tu testbench no sabe qué error tiene el diseño: prueba la especificación.
Comprueba que caza otro error distinto. En `paridad8.vhd` (ya corregido), cambia la inicialización:

```vhdl
    x := '1';                   -- antes: '0'
```

Simula con `--assert-level=error`. **Predice** antes qué caso falla primero.

<details>
<summary>Qué sale y por qué</summary>

Falla el primer ejemplo de la especificación: con `x := '1'`, todas las paridades salen al revés y
`00000000` da `par = 0`. El mismo testbench, sin cambiar una línea, caza un error completamente distinto,
porque comprueba lo que el bloque **debe** hacer y no lo que hace. Vuelve a dejar `x := '0';`.

</details>

## Mejora

**Haz el modelo independiente del tamaño.** La función `unos` ya usa `v'range`, así que cuenta los bits de un
vector de cualquier tamaño. El barrido, en cambio, tiene escritos a mano el `255` y el `8`. Cámbialos por
`2**d'length - 1` y `d'length` y comprueba que la salida no cambia (sigue dando 268 casos OK). Si mañana
el otro equipo entrega una versión de 16 bits, el modelo no hay que tocarlo.

## Reto

### 1 — Comprobar una propiedad en vez de un valor

**La situación:** el otro equipo entrega una versión 2 que añade una salida y te avisa de que han tocado
cómo se calculan `par` e `impar`. Quieres que tu testbench vigile, además de los valores, la propiedad que
dice la especificación: «en todo momento vale `'1'` exactamente una de las dos salidas». Un compañero dice
que ya se comprueba con `impar = not epar`.

**Qué haces:** añade al testbench un proceso aparte, `vigilar`, que despierte cada vez que cambien `par` o
`impar` y compruebe que no valen lo mismo. Para probar que funciona, rompe el diseño (ya corregido)
asignando `impar <= x;` y `par <= x;` y simula.

**Pistas:** un proceso con [lista de sensibilidad](../glosario/03-combinacional.md#lista-de-sensibilidad), `process (par, impar)`, se reevalúa en cada cambio de
cualquiera de las dos. Dentro, un `assert par /= impar report … severity error;`. Al arrancar las dos valen
`'U'`: compruébalo solo cuando sean `'0'` o `'1'` (`par /= 'U'`).

**Lo que buscas:** que tu testbench pare con un mensaje del proceso `vigilar` cuando las dos salidas
coinciden, y que con el diseño corregido siga dando `268 casos OK`.

<details>
<summary>Ver solución</summary>

Pega el proceso dentro de la `architecture`, después de `estimulos` (antes de `end architecture sim;`):

```vhdl
  -- Propiedad de la especificación: exactamente una de las dos salidas a '1', siempre
  vigilar: process (par, impar)
  begin
    if par /= 'U' and impar /= 'U' then
      assert par /= impar
        report "par=" & to_string(par) & " e impar=" & to_string(impar)
             & ": la especificación dice que siempre vale '1' exactamente una"
        severity error;
    end if;
  end process vigilar;
```

En el diseño, cambia `par <= not x;` por `par <= x;` y simula:

```text
paridad8_tb.vhd:102:7:@0ms:(assertion error): par=0 e impar=0: la especificación dice que siempre vale '1' exactamente una
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

Con el diseño corregido:

```text
paridad8_tb.vhd:78:5:@120ns:(report note): dirigidos: 12 casos
paridad8_tb.vhd:86:5:@2680ns:(report note): barrido exhaustivo: 256 casos
paridad8_tb.vhd:94:5:@2690ns:(report note): paridad8: 268 casos OK
simulation finished @2690ns
0
```

El proceso `vigilar` para la simulación en `@0ms`, en el primer instante: con `par <= x` las dos salidas
valen 0 a la vez, y lo detecta antes de que `probar` haya comprobado ningún caso. Con el diseño corregido no
dice nada y el testbench sigue dando 268 casos OK. Vuelve a dejar `par <= not x;`.

**La regla:** además de comparar valores en instantes concretos, un testbench puede vigilar **propiedades**
que la especificación exige siempre; un proceso aparte las comprueba en cada cambio, sin depender de qué
casos haya elegido nadie.

</details>

## Errores frecuentes

| Síntoma | Causa probable | Cómo arreglarlo |
|---------|----------------|-----------------|
| `paridad8: 0 casos OK` después de pegar los casos | Has pegado los casos en la zona de declaraciones, o el fichero no está guardado | Los casos van debajo de `-- CASOS: …`; guarda y reanaliza |
| `'end' is expected instead of 'procedure'` al analizar el testbench | Has pegado el procedimiento debajo de `-- CASOS`, después del `begin` del proceso | Los procedimientos, funciones y variables van debajo de `-- DECLARACIONES`, antes del `begin` |
| `variable v` o `epar` no declarada | Te falta el bloque del modelo del paso 6 en las declaraciones | Pega el bloque entero, con las dos variables |
| Hay 130 `assertion error` y el código es 0 | Has simulado sin `--assert-level=error` para diagnosticar | Para garantizar, simula siempre con la opción |
| Después de «arreglar», el testbench pasa pero `d = 128` sigue mal en la placa | Has cambiado el valor esperado del testbench en vez del diseño | El testbench es la especificación: recupéralo (`git checkout -- paridad8_tb.vhd`) y arregla el bucle del diseño |
| `se esperaban 268 casos y se han probado 267` | Has quitado o añadido un caso sin actualizar la cuenta | Que la cuenta del `assert` de cobertura coincida con tus casos |

## Conclusiones

### Qué es un testbench desde una especificación

Un testbench escrito sin mirar el código del diseño, a partir de lo que el diseño **promete**: sus entradas,
sus salidas y sus reglas. Trata el diseño como una caja negra y decide qué casos probar por lo que dice la
especificación (ejemplos, esquinas, todo el rango), no por cómo está hecho por dentro.

```text
especificación ──► casos (ejemplos, esquinas, barrido) + modelo de referencia
                               │
diseño ajeno (caja negra) ─────┴──► assert: «d=…: se esperaba …, pero el circuito da …»
```

### Cómo debe ser

| Requisito | En el lab |
|-----------|-----------|
| Se escribe desde la especificación, no desde el código | La cabecera de `paridad8.vhd`; el código, al final |
| Mensajes que dicen el dato, lo esperado y lo obtenido | `d=10000000: se esperaba par=0 …, pero el circuito da par=1 …` |
| Ejemplos de la especificación, esquinas y, si cabe, todo el rango | 3 + 9 + 256 |
| Modelo de referencia distinto del diseño | `unos(v)` cuenta con `if`; el diseño encadena XOR |
| Cobertura comprobada | `assert casos = 3 + 9 + 256` |
| Se arregla el diseño, no el test | El bucle `0 to 6` → `0 to 7` |

### Dónde se rompe y cómo lo has detectado

| Fallo | Cómo lo has visto | Qué provoca |
|-------|-------------------|-------------|
| Testbench sin casos | «0 casos OK» y código 0 | Un visto bueno que no prueba nada |
| Solo los ejemplos de la especificación | 3 casos OK con el diseño roto | Se da por bueno un bloque que falla en 128 de 256 bytes |
| Bucle `0 to 6` en el diseño | Esquina `10000000` y 128 fallos del barrido, todos con `d(7) = 1` | `d(7)` no se cuenta: paridad al revés en la mitad de los bytes |
| Diagnosticar con `--assert-level=error` | Solo se ve el primer fallo | Para ver el [patrón](../glosario/06-simulacion.md#patron-de-fallo), una pasada sin la opción y `grep` |

### Cómo se perfecciona

- Pide siempre la especificación por escrito y conviértela en una tabla de «lo que dice → lo que compruebo».
- Empieza por los ejemplos, sigue por las esquinas (cada bit solo, todos a 0, todos a 1, los límites) y cierra
  con el barrido si cabe; si no cabe, casos aleatorios y cobertura funcional (OSVVM, UVVM, cocotb).
- Vigila con un proceso aparte las propiedades que deben cumplirse siempre.
- Cuando el testbench falla, usa el patrón de los fallos para localizar el error **antes** de abrir el código.

### En una frase

> 🔑 Un testbench escrito desde la especificación encuentra los errores de un diseño que no conoces, y su mensaje te dice dónde buscarlos.
