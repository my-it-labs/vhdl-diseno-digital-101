# Lab — Casos dirigidos y exhaustivos

[← Página anterior](00-simulacion-y-testbench.md) · [Siguiente página →](02-lab-medir-tiempos.md)

En este lab practicas los **casos de prueba**: los **[dirigidos](../glosario/06-simulacion.md#caso-dirigido)**, que eliges y escribes a mano, y el
**[barrido exhaustivo](../glosario/01-diseno-digital.md#barrido-exhaustivo)**, que prueba todas las combinaciones contra un **[modelo de referencia](../glosario/06-simulacion.md#modelo-de-referencia)**. El ejercicio
es un sumador de 3 bits ya hecho y su [testbench](../glosario/01-diseno-digital.md#testbench) en dos fases (`ejercicios/M06-01-casos-dirigidos-y-exhaustivos/`).
Le metes un error que los casos dirigidos no ven y el barrido sí, y al final escribes tú el testbench
de un [comparador](../glosario/03-combinacional.md#comparador) de 4 bits.

### Objetivo

Comprender qué son los casos de prueba dirigidos y exhaustivos: cómo funcionan, cómo deben ser, cómo se
detectan sus debilidades y cómo se mejoran.

### Punto de partida

- Codespace del curso abierto (terminal en `/workspaces/vhdl-diseno-digital-101`).
- Ejercicio: `ejercicios/M06-01-casos-dirigidos-y-exhaustivos/`, con el diseño en tres ficheros
  (`semisumador.vhd`, `sumador_completo.vhd`, `sumador_tresbits.vhd`), el testbench `sumador_tresbits_tb.vhd`
  y `placa.yaml`. El diseño está bien y su testbench pasa.
- Si has tocado los ficheros en otro momento, vuelve al estado de partida.

Desde la raíz del repositorio: deja la carpeta como viene en el curso.

```bash
git checkout -- ejercicios/M06-01-casos-dirigidos-y-exhaustivos
```

Entra en la carpeta del ejercicio:

```bash
cd ejercicios/M06-01-casos-dirigidos-y-exhaustivos
```

### Qué está pasando

Un sumador de 3 bits suma `a + b + cin` y da el resultado en 4 bits: `cout & s`, de 0 a 15. Se construye
con tres sumadores completos, uno por columna, y el acarreo pasa de una columna a la siguiente (*ripple carry*).
En un chip de verdad, un sumador así está dentro de cada [ALU](../glosario/03-combinacional.md#alu), [contador](../glosario/04-secuencial.md#contador) o filtro: si falla una sola
combinación, el fallo aparece meses después en un sitio que no tiene nada que ver.

¿Cómo sabes que funciona? Con un testbench que prueba casos. Hay dos formas de elegirlos, y este testbench
usa las dos:

| | Casos dirigidos (fase 1) | Barrido exhaustivo (fase 2) |
|---|---|---|
| Quién elige los casos | Tú, a mano, pensando qué puede fallar | Un bucle: **todas** las combinaciones |
| Qué se espera | Lo escribes tú en cada caso (`'1', "000"`) | Lo calcula un **modelo de referencia** (`va + vb + vc`) |
| Cuántos | 15 | 2⁷ = 128 (7 bits de entrada) |
| Para qué sirven | Documentan la intención y fallan con un mensaje que se entiende | No dejan huecos: si cabe, se prueba todo |
| Su debilidad | Solo ven lo que se te ocurrió | Solo caben si hay pocas entradas; el modelo puede estar mal |

### 1 — Leer la especificación: los casos dirigidos

El testbench es la **especificación** del sumador: antes que el diseño, se lee lo que se le pide. Abre
[`sumador_tresbits_tb.vhd`](../../ejercicios/M06-01-casos-dirigidos-y-exhaustivos/sumador_tresbits_tb.vhd)
y busca la **fase 1**. Cada línea es un caso, con su comentario legible `a + b + cin = n   (cout) s`:

```vhdl
    -- Propagación: el acarreo recorre las tres columnas
    probar("111", "001", '0',  '1', "000");  --  7 + 1 + 0 =  8   (1) 000
    probar("111", "000", '1',  '1', "000");  --  7 + 0 + 1 =  8   (1) 000
```

Los 15 casos están agrupados por lo que comprueban:

| Grupo | Casos | Qué comprueba |
|-------|-------|---------------|
| Neutro | `0+0+0`, `5+0+0`, `0+5+0` | Sumar cero no cambia nada, ni por `a` ni por `b` |
| Acarreo de entrada | `0+0+1`, `2+1+1` | `cin` suma 1 |
| Sin acarreo | `1+2+0`, `4+2+0` | Cada columna suma sola, sin pasar nada a la siguiente |
| Acarreo interno | `1+1+0`, `3+3+0` | Una columna genera acarreo y la siguiente lo usa |
| Propagación | `7+1+0`, `7+0+1` | El acarreo recorre las tres columnas hasta `cout` |
| [Desbordamiento](../glosario/04-secuencial.md#desbordamiento) | `4+4+0`, `6+3+0` | El resultado no cabe en 3 bits y `cout = 1` |
| Máximos | `7+7+0`, `7+7+1` | Los valores más altos: 14 y 15 |

El procedimiento `probar` aplica el caso, espera `T` (el tiempo solo avanza con `wait`) y compara. Si no
coincide, el mensaje dice **qué se esperaba y qué da el circuito**:

```vhdl
      assert cout = ecout and s = es
        report "a=" & to_string(va) & " b=" & to_string(vb) & " cin=" & to_string(vcin)
             & ": se esperaba " & to_string(ecout & es)
             & ", pero el circuito da " & to_string(cout & s)
        severity error;
```

### 2 — Simular

Analizas los ficheros de abajo arriba (el semisumador antes del sumador completo que lo usa, y el testbench
al final), elaboras el testbench y lo simulas.

GHDL no crea la carpeta de trabajo:

```bash
mkdir -p build
```

Analiza de abajo arriba: primero lo que otros usan, al final el testbench.

```bash
ghdl -a --std=08 --workdir=build semisumador.vhd sumador_completo.vhd sumador_tresbits.vhd sumador_tresbits_tb.vhd
```

Elabora el testbench (la entidad, no el fichero):

```bash
ghdl -e --std=08 --workdir=build sumador_tresbits_tb
```

Simula: para con error si un assert falla y graba las ondas.

```bash
ghdl -r --std=08 --workdir=build sumador_tresbits_tb --assert-level=error --wave=build/wave.ghw
echo $?   # 0 = todo bien, 1 = algún assert ha fallado
```

Fichas: [`ghdl -a`](../comandos-lab.md#ghdl-a) · [`ghdl -e`](../comandos-lab.md#ghdl-e) · [`ghdl -r`](../comandos-lab.md#ghdl-r)

**Resultado esperado:**

```text
sumador_tresbits_tb.vhd:82:5:@150ns:(report note): fase 1: 15 casos dirigidos OK
sumador_tresbits_tb.vhd:107:5:@1430ns:(report note): fase 2: 128 casos exhaustivos OK
sumador_tresbits_tb.vhd:110:5:@1440ns:(report note): sumador_tresbits: 143 casos OK
simulation finished @1440ns
0
```

**Cómo se lee:** la fase 1 termina en `@150ns` (15 casos × 10 ns) y la fase 2 en `@1430ns` (128 casos más).
El `wait for T` final deja 10 ns más para ver el último caso en las ondas: `@1440ns`. Código 0: ningún
`assert` ha fallado.

> [!TIP]
> Cuando ya sabes qué hacen estos comandos, el atajo [`scripts/sim.sh`](../comandos-lab.md#sim-sh) los
> encadena (con `ghdl -i` y `ghdl -m`, que resuelven el orden solos). Desde la raíz del repositorio:
>
> ```bash
> # Mismos pasos que a mano: mkdir, ghdl -i, ghdl -m y ghdl -r --assert-level=error
> scripts/sim.sh ejercicios/M06-01-casos-dirigidos-y-exhaustivos
> ```
>
> Da la misma salida y el mismo [código de salida](../glosario/06-simulacion.md#assert-level).

### 3 — Leer el barrido exhaustivo

Vuelve al testbench y busca la **fase 2**. Tres bucles anidados recorren las 8 × 8 × 2 = 128 combinaciones:

```vhdl
    for va in 0 to 7 loop
      for vb in 0 to 7 loop
        for vc in 0 to 1 loop
          a   <= std_logic_vector(to_unsigned(va, 3));   -- entero -> bits
          b   <= std_logic_vector(to_unsigned(vb, 3));
          cin <= '1' when vc = 1 else '0';
          wait for T;

          esperado := va + vb + vc;                      -- modelo de referencia
          obtenido := to_integer(unsigned(cout & s));    -- bits -> entero
```

| Pieza | Qué hace |
|-------|----------|
| `for va in 0 to 7 loop` | Un bucle del testbench recorre **números enteros**: no es hardware, es el «mundo exterior» generando estímulos |
| `to_unsigned(va, 3)` y `std_logic_vector(…)` | Entero → 3 bits [sin signo](../glosario/02-lenguaje-vhdl.md#unsigned-signed) → vector, para poder asignarlo a `a` |
| `esperado := va + vb + vc` | El **modelo de referencia**: la misma suma, hecha con enteros, de una forma que no puede equivocarse igual que el circuito |
| `to_integer(unsigned(cout & s))` | Bits → entero: la palabra completa de 4 bits del resultado, como número |
| `assert obtenido = esperado` | Compara el circuito con el modelo, y el mensaje dice los dos números |

El modelo no repite el diseño (tres sumadores completos encadenados), sino que calcula lo mismo de otra
manera. Si los dos coinciden en las 128 combinaciones, el sumador está bien en todas.

### 4 — Ver las ondas en Surfer

Abre las ondas para ver un caso dirigido. Desde la carpeta del ejercicio:

```bash
# Abre el fichero de ondas en Surfer (o haz clic en build/wave.ghw en el Explorador)
code build/wave.ghw
```

1. En **Scopes**, haz clic en `sumador_tresbits_tb` ([añadir señales](../surfer.md#anadir-senales)).
2. En **Variables**, añade **todas las entradas y las salidas**: `a`, `b`, `cin`, `s` y `cout`.
3. Clic derecho en `a`, `b` y `s` → **Format** → **Unsigned** ([ver un bus como número](../surfer.md#formato-bus)).
4. Haz clic en las ondas entre **40 ns y 50 ns** para poner ahí el [cursor](../surfer.md#cursores).

**Resultado esperado:** en ese tramo, `a = 2`, `b = 1`, `cin = 1`, `s = 4` y `cout = 0`: es el caso
`2 + 1 + 1 = 4` del grupo «acarreo de entrada». Hacia el final, a partir de 1270 ns, la banda de `a`
se queda en 7 y la de `b` va de 0 a 7: es el último tramo del barrido.

> [!WARNING]
> Si no añades `cin`, ves `a = 2`, `b = 1` y `s = 4`, y parece que el sumador hace `2 + 1 = 4`. No es un
> fallo: es `2 + 1 + 1`. A David le pasó de verdad. Añade siempre todas las entradas.

Las ondas son una **grabación** de la simulación: los mensajes de `assert` no salen aquí, salen en la terminal.

### 5 — Romper: un error que los casos dirigidos no ven

Un compañero «optimiza» la última columna: en vez de instanciar el tercer sumador completo, escribe las
ecuaciones a mano. Y se deja un término del acarreo. En
[`sumador_tresbits.vhd`](../../ejercicios/M06-01-casos-dirigidos-y-exhaustivos/sumador_tresbits.vhd),
sustituye estas dos líneas:

```vhdl
  sumador_columna03: entity work.sumador_completo
    port map (a => a(2), b => b(2), cin => c2,  s => s(2), cout => cout);
```

por estas:

```vhdl
  s(2) <= a(2) xor b(2) xor c2;
  cout <= (a(2) and b(2)) or (a(2) and c2);   -- falta el término (b(2) and c2)
```

Guarda y vuelve a analizar y simular. Como has cambiado el diseño, se analiza todo otra vez (el testbench
también, o quedaría [obsoleto](../glosario/01-diseno-digital.md#unidad-obsoleta)).

Reanaliza todo, de abajo arriba:

```bash
ghdl -a --std=08 --workdir=build semisumador.vhd sumador_completo.vhd sumador_tresbits.vhd sumador_tresbits_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build sumador_tresbits_tb
```

Simula con `--assert-level=error`: para en el primer fallo.

```bash
ghdl -r --std=08 --workdir=build sumador_tresbits_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
sumador_tresbits_tb.vhd:82:5:@150ns:(report note): fase 1: 15 casos dirigidos OK
sumador_tresbits_tb.vhd:98:11:@310ns:(assertion error): 0 + 7 + 1: se esperaba 8, pero el circuito da 0
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** los **15 casos dirigidos pasan**. El barrido exhaustivo para en `0 + 7 + 1`: esperaba 8
(`1000`) y el circuito da 0 (`0000`), es decir, ha perdido el `cout`. Si el testbench solo tuviera la fase 1,
este sumador habría pasado por bueno.

### 6 — Leer el patrón de todos los fallos

Con `--assert-level=error` la simulación para en el primer fallo, que es lo que quieres para **garantizar**.
Para **diagnosticar**, a veces interesa ver todos los fallos de una pasada: simula sin esa opción,
sabiendo que entonces el código de salida no sirve.

```bash
# Sin --assert-level=error: GHDL avisa de cada fallo y sigue (y acaba con 0 aunque haya fallos)
ghdl -r --std=08 --workdir=build sumador_tresbits_tb
echo $?
```

**Resultado esperado:**

```text
sumador_tresbits_tb.vhd:82:5:@150ns:(report note): fase 1: 15 casos dirigidos OK
sumador_tresbits_tb.vhd:98:11:@310ns:(assertion error): 0 + 7 + 1: se esperaba 8, pero el circuito da 0
sumador_tresbits_tb.vhd:98:11:@450ns:(assertion error): 1 + 6 + 1: se esperaba 8, pero el circuito da 0
sumador_tresbits_tb.vhd:98:11:@460ns:(assertion error): 1 + 7 + 0: se esperaba 8, pero el circuito da 0
sumador_tresbits_tb.vhd:98:11:@470ns:(assertion error): 1 + 7 + 1: se esperaba 9, pero el circuito da 1
sumador_tresbits_tb.vhd:98:11:@590ns:(assertion error): 2 + 5 + 1: se esperaba 8, pero el circuito da 0
sumador_tresbits_tb.vhd:98:11:@600ns:(assertion error): 2 + 6 + 0: se esperaba 8, pero el circuito da 0
sumador_tresbits_tb.vhd:98:11:@610ns:(assertion error): 2 + 6 + 1: se esperaba 9, pero el circuito da 1
sumador_tresbits_tb.vhd:98:11:@620ns:(assertion error): 2 + 7 + 0: se esperaba 9, pero el circuito da 1
sumador_tresbits_tb.vhd:98:11:@630ns:(assertion error): 2 + 7 + 1: se esperaba 10, pero el circuito da 2
sumador_tresbits_tb.vhd:98:11:@730ns:(assertion error): 3 + 4 + 1: se esperaba 8, pero el circuito da 0
sumador_tresbits_tb.vhd:98:11:@740ns:(assertion error): 3 + 5 + 0: se esperaba 8, pero el circuito da 0
sumador_tresbits_tb.vhd:98:11:@750ns:(assertion error): 3 + 5 + 1: se esperaba 9, pero el circuito da 1
sumador_tresbits_tb.vhd:98:11:@760ns:(assertion error): 3 + 6 + 0: se esperaba 9, pero el circuito da 1
sumador_tresbits_tb.vhd:98:11:@770ns:(assertion error): 3 + 6 + 1: se esperaba 10, pero el circuito da 2
sumador_tresbits_tb.vhd:98:11:@780ns:(assertion error): 3 + 7 + 0: se esperaba 10, pero el circuito da 2
sumador_tresbits_tb.vhd:98:11:@790ns:(assertion error): 3 + 7 + 1: se esperaba 11, pero el circuito da 3
sumador_tresbits_tb.vhd:107:5:@1430ns:(report note): fase 2: 128 casos exhaustivos OK
sumador_tresbits_tb.vhd:110:5:@1440ns:(report note): sumador_tresbits: 143 casos OK
simulation finished @1440ns
0
```

**Cómo se lee:** son 16 fallos de 128, y todos tienen lo mismo:

| Lo que se repite | Qué significa |
|------------------|---------------|
| `a` vale 0..3 | `a(2) = 0` |
| `b` vale 4..7 | `b(2) = 1` |
| La suma pasa de 7 | Llega acarreo a la columna 2 (`c2 = 1`) |
| El circuito da 8 menos | Se pierde `cout`, el bit de peso 8 |

Es justo el término que falta: `b(2) and c2`. Y fíjate en `1 + 7 + 0`: falla, pero `7 + 1 + 0` está en los
casos dirigidos y pasa. Los dirigidos probaron la propagación con `a = 7`, nunca con `b = 7`.

Fíjate también en el final: hay 16 `assertion error` y aun así sale `143 casos OK` y código **0**. El
`report` final se ejecuta igual, porque sin `--assert-level=error` nada para la simulación. Por eso los
comandos del curso siempre lo llevan.

Deja el diseño como estaba:

```bash
# Recupera sumador_tresbits.vhd tal como viene en el curso
git checkout -- sumador_tresbits.vhd
```

### 7 — Romper: un error que ven los dos

Ahora un error en la pieza más pequeña: en
[`semisumador.vhd`](../../ejercicios/M06-01-casos-dirigidos-y-exhaustivos/semisumador.vhd), cambia el
acarreo de `and` a `or`:

```vhdl
  cout <= a or b;      -- antes: a and b
```

Reanaliza todo y simula:

```bash
ghdl -a --std=08 --workdir=build semisumador.vhd sumador_completo.vhd sumador_tresbits.vhd sumador_tresbits_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build sumador_tresbits_tb
```

```bash
ghdl -r --std=08 --workdir=build sumador_tresbits_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
sumador_tresbits_tb.vhd:37:7:@20ns:(assertion error): a=101 b=000 cin=0: se esperaba 0101, pero el circuito da 1011
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** falla el **segundo caso dirigido**, `5 + 0 + 0`, en `@20ns`. El semisumador está en las
seis mitades de los tres sumadores completos, así que el error sale casi en cualquier caso (sin
`--assert-level=error` se cuentan 96 fallos en los 143 casos). Un error así lo ven los dos tipos de
casos; el dirigido lo cuenta mejor, porque dice qué bits esperaba (`0101`) y cuáles salen (`1011`).

> [!IMPORTANT]
> **El testbench es la especificación: se arregla el diseño, no el test.** A David le pasó al revés:
> cambió `and` por `or`, el testbench falló y «arregló» los valores esperados del testbench para que pasara.
> El resultado fue un testbench que certificaba un sumador que no suma.

```bash
# Recupera el semisumador correcto
git checkout -- semisumador.vhd
```

### 8 — Míralo en la placa

Pasa el testbench → míralo en la [placa virtual](../placa-virtual.md). Desde la raíz del repositorio:

```bash
# Vuelve a la raíz y monta el sumador en la placa (puerto 8080)
cd /workspaces/vhdl-diseno-digital-101
scripts/placa.sh ejercicios/M06-01-casos-dirigidos-y-exhaustivos
```

Ficha: [`scripts/placa.sh`](../comandos-lab.md#placa-sh)

**Resultado esperado** (última línea; Codespaces abre la página, o búscala en **PUERTOS** (PORTS) → 8080 → **Abrir en el navegador**):

```text
     0.00ns INFO     cocotb.sumador_tresbits            Placa virtual de 'sumador_tresbits' en http://localhost:8080  (Ctrl+C para parar)
```

En **ENTRADAS**, pon `a = 6` (`110`), `b = 3` (`011`) y `cin = 0`. En **SALIDAS**, `cout` se enciende y `s`
vale 1 (`001`): 6 + 3 = 9 = `1001`. En el **Osciloscopio**, la traza `cout&s` muestra la palabra completa
del resultado como un solo número. Prueba `7 + 7 + 1`: `cout = 1` y `s = 7`, es decir, 15.

La placa enseña; el testbench con `assert` garantiza: en la placa has probado dos o tres sumas, el testbench
prueba 143 cada vez. Para pararla, `Ctrl+C`. Vuelve después a la carpeta del ejercicio:

```bash
# Vuelve a la carpeta del ejercicio
cd ejercicios/M06-01-casos-dirigidos-y-exhaustivos
```

## Comprueba tu entendimiento

**Cuántos casos hay en cada fase**
Cuenta las llamadas a `probar` de la fase 1 y calcula las vueltas de los tres bucles de la fase 2.
→ 15 dirigidos y 8 × 8 × 2 = 128 exhaustivos: los 143 del mensaje final, y los 1440 ns de simulación (143 × 10 ns + 10 ns).

**Qué caso falla con la columna 2 rota**
Con el cambio del paso 5, busca en la salida el primer fallo y escribe `a`, `b` y `cin` en binario.
→ `0 + 7 + 1`: `a = 000`, `b = 111`, `cin = 1`. Con `a(2) = 0`, `b(2) = 1` y acarreo en la columna 2, falta `b(2) and c2`.

**Para qué sirve `--assert-level=error`**
Compara el `echo $?` de los pasos 5 y 6.
→ Con la opción, 1; sin ella, 0 aunque haya 16 fallos. Un script o una integración continua que mire el código de salida solo ve el fallo con la opción.

## Investiga

**¿`xor` en vez de `or` en el sumador completo rompe algo?** En
[`sumador_completo.vhd`](../../ejercicios/M06-01-casos-dirigidos-y-exhaustivos/sumador_completo.vhd), el
acarreo de salida es `c1 or c2`. Alguien propone `c1 xor c2`. Antes de probarlo, piensa: ¿pueden valer `c1`
y `c2` los dos `'1'` a la vez? (`c1 = a and b`; `c2 = (a xor b) and cin`.) Después cámbialo y simula:

```vhdl
  acarreo_salida: cout <= c1 xor c2;   -- antes: c1 or c2
```

Reanaliza todo y simula:

```bash
ghdl -a --std=08 --workdir=build semisumador.vhd sumador_completo.vhd sumador_tresbits.vhd sumador_tresbits_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build sumador_tresbits_tb
```

```bash
ghdl -r --std=08 --workdir=build sumador_tresbits_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

<details>
<summary>Qué sale y por qué</summary>

```text
sumador_tresbits_tb.vhd:82:5:@150ns:(report note): fase 1: 15 casos dirigidos OK
sumador_tresbits_tb.vhd:107:5:@1430ns:(report note): fase 2: 128 casos exhaustivos OK
sumador_tresbits_tb.vhd:110:5:@1440ns:(report note): sumador_tresbits: 143 casos OK
simulation finished @1440ns
0
```

Pasa todo. `or` y `xor` solo se diferencian cuando las dos entradas valen `'1'`, y eso aquí no ocurre nunca:
si `c1 = 1`, entonces `a = b = 1` y `a xor b = 0`, así que `c2 = 0`. Los dos diseños son **equivalentes**,
y el barrido exhaustivo lo **demuestra**: ha probado las 128 combinaciones, no unas cuantas. Un caso dirigido
solo te diría «en estos casos coinciden». Deja el `or` como estaba (`git checkout -- sumador_completo.vhd`).

</details>

## Experimenta

**Predice:** con la columna 2 rota del paso 5, si añades a la fase 1 el caso `1 + 7 + 0`, ¿qué fase para la
simulación y en qué instante?

Vuelve a meter el error del paso 5 en `sumador_tresbits.vhd` y añade esta línea en el grupo «Propagación»
de la fase 1, debajo de `7 + 0 + 1`:

```vhdl
    probar("001", "111", '0',  '1', "000");  --  1 + 7 + 0 =  8   (1) 000
```

Reanaliza todo y simula:

```bash
ghdl -a --std=08 --workdir=build semisumador.vhd sumador_completo.vhd sumador_tresbits.vhd sumador_tresbits_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build sumador_tresbits_tb
```

```bash
ghdl -r --std=08 --workdir=build sumador_tresbits_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
sumador_tresbits_tb.vhd:37:7:@120ns:(assertion error): a=001 b=111 cin=0: se esperaba 1000, pero el circuito da 0000
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** ahora para la **fase 1**, en el caso nuevo (el 12.º, `@120ns`). Un caso dirigido bien elegido
caza el error con un mensaje claro; pero tenías que haber pensado en él. Los casos dirigidos son tan buenos
como quien los elige; el barrido exhaustivo no depende de eso. Deja los dos ficheros como estaban:

```bash
# Recupera el diseño y el testbench del curso
git checkout -- sumador_tresbits.vhd sumador_tresbits_tb.vhd
```

## Constrúyelo tú: tu propio testbench de un comparador

**Qué está pasando:** hasta aquí el testbench venía hecho y tú lo leías, lo simulabas y rompías el diseño.
Ahora la pieza que escribes es **el testbench**. El diseño, un comparador de 4 bits sin signo
(`comparador4.vhd`: entradas `a` y `b` de 0 a 15; salidas `igual`, `mayor` y `menor`), está bien y no se
toca. Tú decides qué casos dirigidos merecen la pena y escribes el barrido de las 16 × 16 = 256 combinaciones
con su modelo de referencia. El esqueleto termina con un `assert` de **[cobertura](../glosario/06-simulacion.md#cobertura)**: comprueba que se han
probado todos los casos prometidos, así que un testbench vacío no puede pasar.

**Cómo se trabaja en cada paso:**

1. Lees para qué es el paso y qué hace el bloque.
2. Copias el bloque y lo pegas en el fichero, **debajo del comentario de ese paso** (`-- --- PASO N …`), en lugar de la línea `-- (pega aquí el bloque del paso N)`.
3. Guardas y vuelves a simular con los mismos comandos. La salida cambia paso a paso: cada vez se prueban más casos.

### 1 — Abrir el esqueleto y simularlo tal cual

**Para qué:** ver qué te dan hecho y comprobar que, sin casos, el testbench no pasa.

**Qué ocurre:** abres [`construye/M06-01-casos-dirigidos-y-exhaustivos/comparador4_tb.vhd`](../../construye/M06-01-casos-dirigidos-y-exhaustivos/comparador4_tb.vhd).
Ya trae la entidad sin puertos, las señales, la [instancia](../glosario/07-buenas-practicas.md#instancia) del diseño, la constante `DIRIGIDOS := 8`, el
contador `casos`, las [variables](../glosario/03-combinacional.md#variable) del modelo (`eig`, `ema`, `eme`) y el procedimiento `probar`, que aplica
`a` y `b`, espera, compara las tres salidas y suma 1 a `casos`. Debajo, los huecos de los pasos 2 y 3 y la
comprobación de cobertura. Lo simulas sin tocar nada.

Desde la raíz del repositorio, entra en la carpeta de la pieza:

```bash
cd /workspaces/vhdl-diseno-digital-101/construye/M06-01-casos-dirigidos-y-exhaustivos
mkdir -p build
```

El diseño primero, tu testbench después:

```bash
ghdl -a --std=08 --workdir=build comparador4.vhd comparador4_tb.vhd
```

Elabora `comparador4_tb`:

```bash
ghdl -e --std=08 --workdir=build comparador4_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build comparador4_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
comparador4_tb.vhd:58:5:@10ns:(assertion error): se esperaban 264 casos y se han probado 0
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** el diseño está bien, pero el testbench no ha probado nada, y la cobertura lo delata:
prometía 8 dirigidos + 256 del barrido = 264 casos y lleva 0. Sin esta comprobación, un testbench vacío
diría «OK».

### 2 — Casos dirigidos

**Para qué:** escribir a mano los casos que una persona elegiría para un comparador: iguales, límites (0 y
15) y vecinos donde cambian todos los bits.

**Qué ocurre:** pegas el bloque, guardas y vuelves a analizar y simular con los comandos del paso 1.

Pega debajo de `-- --- PASO 2`:

```vhdl
    -- Casos dirigidos: los elige una persona, cada uno para comprobar algo concreto
    --      a   b   igual mayor menor
    probar( 0,  0,  '1',  '0',  '0');   -- iguales en el límite inferior
    probar(15, 15,  '1',  '0',  '0');   -- iguales en el límite superior
    probar( 9,  9,  '1',  '0',  '0');   -- iguales en medio
    probar( 0, 15,  '0',  '0',  '1');   -- extremos: el mínimo contra el máximo
    probar(15,  0,  '0',  '1',  '0');   -- y al revés
    probar( 7,  8,  '0',  '0',  '1');   -- vecinos que cambian todos los bits: 0111 / 1000
    probar( 8,  7,  '0',  '1',  '0');   -- y al revés
    probar( 1,  0,  '0',  '1',  '0');   -- diferencia mínima, en el bit de menos peso
    report "dirigidos: " & to_string(casos) & " casos";
```

**Resultado esperado:**

```text
comparador4_tb.vhd:61:5:@80ns:(report note): dirigidos: 8 casos
comparador4_tb.vhd:68:5:@90ns:(assertion error): se esperaban 264 casos y se han probado 8
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** los 8 casos pasan (ningún `assertion error` con «se esperaba igual,mayor,menor»), pero la
cobertura sigue fallando: faltan los 256 del barrido. Cada caso de este bloque está para algo: `7` frente a
`8` es el par donde un comparador que mirase solo los 3 bits bajos se equivocaría: en esos bits, `111` > `000`.

### 3 — Barrido exhaustivo con modelo de referencia

**Para qué:** probar las 256 combinaciones de `a` y `b`, cada una contra lo que calcula un modelo de
referencia con enteros.

**Qué ocurre:** pegas el bloque, guardas y simulas.

Pega debajo de `-- --- PASO 3`:

```vhdl
    -- Barrido exhaustivo: las 16 x 16 = 256 combinaciones de a y b
    for va in 0 to 15 loop
      for vb in 0 to 15 loop
        -- Modelo de referencia: lo que DEBE salir, calculado con enteros
        eig := '1' when va = vb else '0';
        ema := '1' when va > vb else '0';
        eme := '1' when va < vb else '0';
        probar(va, vb, eig, ema, eme);  -- aplica, compara y cuenta
      end loop;
    end loop;
    report "barrido exhaustivo: " & to_string(casos) & " casos en total";
```

**Resultado esperado:**

```text
comparador4_tb.vhd:61:5:@80ns:(report note): dirigidos: 8 casos
comparador4_tb.vhd:74:5:@2640ns:(report note): barrido exhaustivo: 264 casos en total
comparador4_tb.vhd:81:5:@2650ns:(report note): comparador4: 264 casos OK
simulation finished @2650ns
0
```

**Cómo se lee:** 264 casos y código 0. El modelo usa los operadores de enteros (`va > vb`), que no pueden
equivocarse con el signo ni con los bits; el diseño usa los de `unsigned`. Que coincidan en todas las
combinaciones es la prueba. `eig := '1' when … else '0'` es la [asignación condicional](../glosario/03-combinacional.md#asignacion-condicional) de [VHDL-2008](../glosario/02-lenguaje-vhdl.md#vhdl-2008), ahora
dentro de un proceso, sobre una variable.

### 4 — Decide tú: cuántos casos prometes

**Para qué:** comprobar que la cobertura es un contrato: el número de casos tiene que cuadrar con lo que
dice el testbench.

**Qué ocurre:** **predice** qué pasa si cambias `DIRIGIDOS : natural := 8` por `DIRIGIDOS : natural := 9`,
arriba del fichero, sin añadir ningún caso. Después cámbialo y simula.

**Resultado esperado:**

```text
comparador4_tb.vhd:61:5:@80ns:(report note): dirigidos: 8 casos
comparador4_tb.vhd:74:5:@2640ns:(report note): barrido exhaustivo: 264 casos en total
comparador4_tb.vhd:78:5:@2650ns:(assertion error): se esperaban 265 casos y se han probado 264
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** los 264 casos pasan, pero el testbench prometía 265 y falla. Pasa igual al revés: si
añades un caso dirigido y no actualizas `DIRIGIDOS`, sobra uno y también falla. La regla: un testbench dice
cuántos casos prueba y lo comprueba. Vuelve a dejar `DIRIGIDOS : natural := 8`.

## Reto

### 1 — Tu testbench contra un comparador con signo

**La situación:** otro equipo reescribe el comparador y, para «ahorrarse [conversiones](../glosario/02-lenguaje-vhdl.md#tipado-fuerte)», compara con
`signed` en vez de `unsigned`. Dice que con los números que usan (0..7) da igual. Tu testbench del
«Constrúyelo tú» es la especificación: 0..15 sin signo.

**Qué haces:** en `construye/M06-01-casos-dirigidos-y-exhaustivos/comparador4.vhd`, cambia las líneas de
`mayor` y `menor` para que comparen `signed(a)` con `signed(b)`. Reanaliza los dos ficheros y simula tu
testbench completo.

**Pistas:** `signed(a)` reinterpreta los mismos 4 bits como número con signo (de -8 a 7): `1111` deja de
ser 15 y pasa a ser -1. No toques el testbench.

**Lo que buscas:** que tu testbench pare con un mensaje que diga qué pareja de valores falla, y saber
explicar por qué ese caso concreto.

<details>
<summary>Ver solución</summary>

```vhdl
  mayor <= '1' when signed(a) > signed(b) else '0';
  menor <= '1' when signed(a) < signed(b) else '0';
```

Reanaliza, elabora y simula:

```bash
ghdl -a --std=08 --workdir=build comparador4.vhd comparador4_tb.vhd
```

```bash
ghdl -e --std=08 --workdir=build comparador4_tb
```

```bash
ghdl -r --std=08 --workdir=build comparador4_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

```text
comparador4_tb.vhd:40:7:@40ns:(assertion error): a=0 b=15: se esperaba igual,mayor,menor = 001, pero el circuito da 010
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

Lo caza el **4.º caso dirigido** (`@40ns`), el de los extremos: `0` frente a `15`. Con signo, `1111` es -1,
así que el circuito dice «`a` mayor» (`010`) donde la especificación espera «`a` menor» (`001`). Los tres
casos de iguales pasan, porque igualdad no depende del signo. Con 0..7 el equipo tenía razón: en ese rango
los dos comparadores coinciden; el fallo está en 8..15, y por eso los límites son casos obligatorios.
Deja el diseño como estaba:

```bash
# Recupera el comparador correcto
git checkout -- comparador4.vhd
```

**La regla:** los casos de los límites del rango (0 y el máximo) cazan los errores de tipo y de signo; el
testbench, escrito desde la especificación, decide qué es correcto, no lo que el diseño «suele» recibir.

</details>

## Errores frecuentes

| Síntoma | Causa probable | Cómo arreglarlo |
|---------|----------------|-----------------|
| [Surfer](../glosario/01-diseno-digital.md#surfer) muestra `2 + 1 = 4` | No has añadido `cin` a la vista | Añade todas las entradas (`a`, `b`, `cin`) |
| `architecture "sim" of "sumador_tresbits_tb" is obsoleted by entity "sumador_tresbits"` | Has reanalizado solo el diseño | Reanaliza todos los ficheros, el testbench el último |
| `unit "semisumador" not found in library "work"` | Has analizado un fichero antes que la entidad que instancia | Orden de abajo arriba: `semisumador.vhd sumador_completo.vhd sumador_tresbits.vhd sumador_tresbits_tb.vhd` |
| Hay `assertion error` en la salida, pero `echo $?` da 0 | Has simulado sin `--assert-level=error` | Añádelo siempre que quieras que un fallo cuente como fallo |
| El testbench pasa después de «arreglarlo» | Has cambiado los valores esperados para que coincidan con el diseño | El testbench es la especificación: recupéralo (`git checkout -- sumador_tresbits_tb.vhd`) y arregla el diseño |
| «Constrúyelo tú»: `se esperaban 264 casos y se han probado 0` | No has pegado los bloques, o están fuera del proceso | Pega cada bloque debajo de su `-- --- PASO N`, dentro de `estimulos: process` |
| «Constrúyelo tú»: `no declarado` en `eig` o `casos` | Has borrado las declaraciones de arriba del proceso al pegar | Recupera el esqueleto (`git checkout -- comparador4_tb.vhd`) y pega solo en los huecos |

## Conclusiones

### Qué son los casos dirigidos y exhaustivos

Dos formas de elegir qué se prueba. Los **dirigidos** son casos escritos a mano, cada uno con una razón
(neutro, acarreo, propagación, límites) y su resultado esperado escrito al lado. El **barrido exhaustivo**
recorre con bucles todas las combinaciones de entrada y compara cada una con un **modelo de referencia**
que calcula lo mismo de otra manera (aquí, con enteros).

```text
dirigidos:   caso elegido ──► diseño ──► ¿= valor escrito a mano?
exhaustivo:  for todas las entradas ──► diseño ──► ¿= modelo (va + vb + vc)?
```

### Cómo deben ser

| Requisito | En el lab |
|-----------|-----------|
| Dirigidos agrupados por lo que comprueban, con comentario legible | Siete grupos, `7 + 1 + 0 = 8 (1) 000` |
| Mensajes con esperado y obtenido | `se esperaba 8, pero el circuito da 0` |
| Exhaustivo cuando las combinaciones caben | 2⁷ = 128 en el sumador, 2⁸ = 256 en el comparador |
| Modelo de referencia distinto del diseño | `va + vb + vc` con enteros; `va > vb` con enteros |
| Cobertura comprobada | `assert casos = DIRIGIDOS + 256` |
| Simular siempre con `--assert-level=error` | Sin él, 16 fallos y código 0 |

### Dónde se rompe y cómo lo has detectado

| Fallo | Cómo lo has visto | Qué provoca |
|-------|-------------------|-------------|
| Falta `b(2) and c2` en la columna 2 | Los 15 dirigidos pasan; el barrido para en `0 + 7 + 1` | Se pierde `cout` en 16 de 128 sumas |
| `or` en vez de `and` en el semisumador | Falla el 2.º caso dirigido, `5 + 0 + 0` | 96 fallos de 143 |
| `xor` en vez de `or` en el sumador completo | Pasan los 143 casos | Nada: son equivalentes, y el barrido lo demuestra |
| Comparador con `signed` | Falla el caso dirigido `0` frente a `15` | Los valores de 8 a 15 se leen como negativos |
| Testbench vacío o incompleto | La cobertura: `se han probado 0` | Un «OK» que no prueba nada |

### Cómo se perfecciona

- Empieza por los dirigidos: documentan la intención y dan el mensaje más claro. Prueba la propagación en
  los dos sentidos (`7 + 1` **y** `1 + 7`).
- Añade el barrido exhaustivo siempre que quepa (hasta unos pocos millones de combinaciones se simulan bien);
  con más entradas, casos aleatorios y cobertura (OSVVM, UVVM o cocotb lo automatizan).
- Escribe el modelo de referencia de otra forma que el diseño, para que no se equivoquen igual.
- Cuenta los casos y comprueba la cuenta: un testbench que no prueba nada no debe poder pasar.

### En una frase

> 🔑 Los casos dirigidos dicen qué te importa probar; el barrido exhaustivo contra un modelo prueba lo que no se te ocurrió.
