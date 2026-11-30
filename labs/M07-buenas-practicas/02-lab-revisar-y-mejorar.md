# Lab — Revisar y mejorar un diseño

[← Página anterior](01-lab-modularidad-y-reutilizacion.md)

En este lab practicas la **[revisión de código](../glosario/07-buenas-practicas.md#revision-de-codigo) hardware**: te llega un diseño que «funciona», lo revisas con
una lista de comprobación y con las herramientas, encuentras lo que su [testbench](../glosario/01-diseno-digital.md#testbench) no ve y lo mejoras paso a
paso sin que el testbench deje de pasar. El ejercicio es un **avisador** escrito en un solo fichero, sin
comentarios y con [nombres opacos](../glosario/07-buenas-practicas.md#convenio-de-nombres) (`ejercicios/M07-02-revisar-y-mejorar/`): cuenta pasos de 0 a 20 y enciende
un aviso desde 15 si la habilitación está activa.

### Objetivo

Comprender qué es la revisión de código hardware (detectar y corregir malas prácticas): cómo funciona,
cómo debe ser, cómo se detectan sus debilidades y cómo se mejora.

### Punto de partida

- Codespace del curso abierto (o el entorno del curso con `scripts/comprobar-entorno.sh` en `Entorno listo`).
- Ejercicio: `ejercicios/M07-02-revisar-y-mejorar/`:

| Fichero | Qué es |
|---------|--------|
| `avisador.vhd` | El diseño heredado: un fichero, sin comentarios |
| `avisador_tb.vhd` | Su testbench: pasa tal cual |
| `placa.yaml` | La [placa virtual](../glosario/01-diseno-digital.md#placa-virtual) del diseño heredado |
| `solucion/` | La versión mejorada (`avisador.vhd`, `base_tiempos.vhd`), el testbench ampliado, el de `base_tiempos` y su `placa.yaml` |

- Si has tocado ficheros de la carpeta, vuelve al estado de partida:

Deja la carpeta del ejercicio como en el repositorio:

```bash
git checkout -- ejercicios/M07-02-revisar-y-mejorar
```

Borra los ficheros nuevos que hayas creado en ella (`base_tiempos.vhd`, `base_tiempos_tb.vhd`):

```bash
git clean -f ejercicios/M07-02-revisar-y-mejorar
```

```bash
# Entra en la carpeta del ejercicio
cd ejercicios/M07-02-revisar-y-mejorar
```

### Qué está pasando

En un proyecto real casi nunca empiezas de cero: heredas un bloque que alguien escribió deprisa, que «va»
y que nadie se atreve a tocar. El testbench pasa, así que parece bueno. Pero un testbench solo prueba lo
que alguien pensó en probar, y la [síntesis](../glosario/02-lenguaje-vhdl.md#sintesis) puede ver cosas que la simulación no enseña. Revisar es mirar
el diseño con tres ojos: **leerlo** con una lista de comprobación, **preguntar a las herramientas**
(`ghdl --synth`) y **ampliar el testbench** con los casos que faltan. Mejorar es cambiarlo **sin romper**
lo que ya funcionaba: con el testbench como [regresión](../glosario/07-buenas-practicas.md#regresion) después de cada cambio.

| En un proyecto real | En este laboratorio |
|---------------------|---------------------|
| Un bloque heredado que «funciona» | `avisador.vhd` |
| Las pruebas que trae | `avisador_tb.vhd`: 25 casos, todos con la habilitación a `1` |
| La revisión de código | La lista de comprobación de la [página de teoría](00-buenas-practicas.md#lista-de-comprobacion) y `ghdl --synth` |
| El caso que nadie probó | Habilitación a `0` con la cuenta por encima de 15 |
| La refactorización | Nombres, [generics](../glosario/04-secuencial.md#generic), sin [latch](../glosario/03-combinacional.md#latch), un solo [driver](../glosario/02-lenguaje-vhdl.md#doble-driver), dos entidades, [cabecera](../glosario/07-buenas-practicas.md#cabecera) |

### 1 — Leer el testbench como especificación

El testbench es lo único documentado del diseño: dice qué tiene que hacer. Abre
[`avisador_tb.vhd`](../../ejercicios/M07-02-revisar-y-mejorar/avisador_tb.vhd).

```vhdl
    for n in 1 to 20 loop                        -- cuenta 1..20: aviso de 15 en adelante
      siguiente;
      if n >= 15 then probar(n, '1'); else probar(n, '0'); end if;
    end loop;

    for n in 0 to 3 loop                         -- vuelve a 0 y sigue: aviso apagado
      siguiente;
      probar(n, '0');
    end loop;
```

La cabecera lo resume: la cuenta avanza un paso cada 50 ciclos de [reloj](../glosario/04-secuencial.md#reloj) (`PASO = 50 * T`, 500 ns), va de
0 a 20 y vuelve a 0, y el aviso se enciende de 15 a 20. Fíjate en lo que **no** hace: `en` vale `'1'` todo
el rato. Nadie ha probado qué pasa con la habilitación apagada.

### 2 — Leer el diseño heredado

Abre [`avisador.vhd`](../../ejercicios/M07-02-revisar-y-mejorar/avisador.vhd). No tiene ni un comentario;
los puertos se llaman `r`, `e`, `q` y `s`, y dentro hay `x1`, `x2`, `t` y `tmp`.

```vhdl
  process(x2)
  begin
    if x2 >= 15 then
      tmp <= '1';
      s   <= '1';
    elsif x2 = 0 then
      tmp <= '0';
      s   <= '0';
    end if;
  end process;

  q <= std_logic_vector(x2);
  s <= tmp and e;
```

Por los nombres del testbench (`port map (clk => clk, r => rst, e => en, q => cuenta, s => aviso)`) se
adivina qué es cada patilla. Lo de dentro hay que deducirlo leyendo.

### 3 — Simular: pasa

Comprueba que el diseño cumple su testbench tal como te lo dan.

GHDL no crea la carpeta de trabajo:

```bash
mkdir -p build
```

Analiza el diseño y su testbench:

```bash
ghdl -a --std=08 --workdir=build avisador.vhd avisador_tb.vhd
```

Elabora el testbench:

```bash
ghdl -e --std=08 --workdir=build avisador_tb
```

Simula: para con error si un assert falla y graba las ondas.

```bash
ghdl -r --std=08 --workdir=build avisador_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

Fichas: [`ghdl -a`](../comandos-lab.md#ghdl-a), [`ghdl -e`](../comandos-lab.md#ghdl-e), [`ghdl -r`](../comandos-lab.md#ghdl-r).

**Resultado esperado:**

```text
../../src/ieee2008/numeric_std-body.vhdl:1721:7:@0ms:(assertion warning): NUMERIC_STD.">=": metavalue detected, returning FALSE
../../src/ieee2008/numeric_std-body.vhdl:1873:7:@0ms:(assertion warning): NUMERIC_STD."=": metavalue detected, returning FALSE
avisador_tb.vhd:66:5:@12285ns:(report note): avisador: 25 casos OK
simulation finished @12285ns
0
```

**Cómo se lee:** 25 casos OK y código 0: por eso el diseño «parece bueno». Los dos `warning` del
principio salen en el instante 0, antes del primer flanco de reloj: la cuenta aún vale `UUUUU` y comparar
`UUUUU >= 15` no tiene sentido. No son errores (lo verás en [Investiga](#investiga)).

### 4 — Revisar con la lista de comprobación

Lee el diseño con la [lista de comprobación de revisión](00-buenas-practicas.md#lista-de-comprobacion),
punto por punto. Esto es lo que se encuentra en `avisador.vhd`:

| Punto de la lista | Qué hay | Líneas |
|-------------------|---------|--------|
| Nombres con significado | `r`, `e`, `q`, `s`, `x1`, `x2`, `t`, `tmp`; la arquitectura se llama `a` | 8–11, 15–19 |
| [Números mágicos](../glosario/07-buenas-practicas.md#numero-magico) | `49`, `20` y `15`: ¿qué son? | 16, 31, 38, 50 |
| Latch | [Proceso combinacional](../glosario/03-combinacional.md#proceso-combinacional) `process(x2)` con un `if … elsif` **sin `else`**: entre 1 y 14 no asigna `tmp` | 48–57 |
| Doble driver | `s` se escribe en el proceso **y** en `s <= tmp and e` | 52, 55, 60 |
| Modularidad | Dos funciones mezcladas en un proceso: una base de tiempos (`x1`, `t`) y un [contador](../glosario/04-secuencial.md#contador) (`x2`) | 22–46 |
| [Etiquetas](../glosario/07-buenas-practicas.md#etiqueta) de procesos | Ningún proceso tiene etiqueta | 22, 48 |
| Documentación | Ni cabecera ni comentarios | todo |
| [Reloj derivado](../glosario/04-secuencial.md#reloj-derivado), reset, anchos | Bien: `t` se usa como [enable](../glosario/04-secuencial.md#enable) (`if t = '1'`), no como reloj; [reset síncrono](../glosario/04-secuencial.md#reset-sincrono); anchos coherentes | — |

Que la lista encuentre algo no dice si importa. Para eso están los dos pasos siguientes.

### 5 — Preguntar a la síntesis

La simulación ejecuta lo que escribiste; la síntesis tiene que convertirlo en un circuito, y es más
estricta. Pídele el circuito del avisador.

```bash
# Sintetiza el diseño (ya analizado en el paso 3)
ghdl --synth --std=08 --workdir=build --out=verilog avisador > build/avisador.v
echo $?
```

Ficha: [`ghdl --synth` + Yosys](../comandos-lab.md#ghdl-synth).

**Resultado esperado:**

```text
avisador.vhd:48:3:error: latch infered for net "tmp" (use --latches)
  process(x2)
  ^
avisador.vhd:48:3:error: latch infered for net "s" (use --latches)
  process(x2)
  ^
avisador.vhd:11:5:error: multiple assignments for "s" offsets 0:0
    s   : out std_logic
    ^
1
```

**Cómo se lee:** la síntesis se niega, con tres motivos que la lista ya apuntaba:

| Mensaje | Qué significa |
|---------|---------------|
| `latch infered for net "tmp"` | El proceso de la línea 48 no asigna `tmp` en todas las ramas: para «recordar» el valor hace falta un **latch** (una memoria sin reloj) |
| `latch infered for net "s"` | Lo mismo para la `s` que escribe ese proceso |
| `multiple assignments for "s"` | `s` tiene **dos drivers**: dos sitios que la escriben a la vez |

La simulación no dijo nada de esto. El testbench pasa porque, con `en = '1'`, los dos drivers de `s`
escriben lo mismo.

### 6 — Añadir al testbench el caso que falta

Un driver escribe `s <= tmp and e` y el otro escribe `s <= '1'` desde 15 sin mirar `e`. Con `e = '0'` y la
cuenta por encima de 15, uno dice `0` y el otro `1`. Escribe el caso en el testbench: pega este bloque en
`avisador_tb.vhd`, después del bucle `for n in 0 to 3 loop … end loop;` y antes del `wait for T;` final.

```vhdl
    -- Caso que faltaba: con la habilitación apagada, el aviso no se enciende
    en <= '0';
    for n in 4 to 16 loop                        -- ni por debajo ni por encima de 15
      siguiente;
      probar(n, '0');
    end loop;
    en <= '1';                                   -- al volver a habilitar, avisa
    wait for T;
    probar(16, '1');
```

A partir de aquí, la **regresión** de cada cambio es este bloque: registra los ficheros, analiza lo que
haya cambiado y simula.

Registra los ficheros en `work`:

```bash
ghdl -i --std=08 --workdir=build *.vhd
```

Analiza lo que haga falta, en orden, y elabora `avisador_tb`:

```bash
ghdl -m --std=08 --workdir=build avisador_tb
```

Simula y graba las ondas:

```bash
ghdl -r --std=08 --workdir=build avisador_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

Ficha: [`ghdl -i` + `ghdl -m`](../comandos-lab.md#ghdl-i-m).

**Resultado esperado:**

```text
../../src/ieee2008/numeric_std-body.vhdl:1721:7:@0ms:(assertion warning): NUMERIC_STD.">=": metavalue detected, returning FALSE
../../src/ieee2008/numeric_std-body.vhdl:1873:7:@0ms:(assertion warning): NUMERIC_STD."=": metavalue detected, returning FALSE
avisador_tb.vhd:33:7:@18275ns:(assertion error): en=0: se esperaba cuenta=15 aviso=0 pero el circuito da cuenta=15 aviso=X
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

**Cómo se lee:** de 4 a 14 pasa (los dos drivers dicen `0`); en 15, uno dice `0` y el otro `1`, y
`std_logic` lo **resuelve** como `X`: desconocido. En un chip serían dos salidas peleando por el mismo
cable. En [Surfer](../glosario/01-diseno-digital.md#surfer) ([abrir](../surfer.md#abrir)), añade `en`, `cuenta` (formato **Unsigned**) y `aviso`: `aviso`
se pinta como `X` desde los 18 µs, justo cuando `cuenta` pasa a 15 con `en` a `0`. El testbench ampliado
falla: es la especificación, así que se arregla el diseño, no el test.

### 7 — Verlo en la placa

Con el diseño heredado, en la placa «parece que va»… hasta que apagas la habilitación.

Vuelve a la raíz del repositorio:

```bash
cd /workspaces/vhdl-diseno-digital-101
```

Monta el avisador heredado en la placa virtual (puerto 8080):

```bash
scripts/placa.sh ejercicios/M07-02-revisar-y-mejorar
```

Ficha: [`scripts/placa.sh`](../comandos-lab.md#placa-sh) · [la placa virtual](../placa-virtual.md#arrancar).

**Resultado esperado** (en la terminal, entre los mensajes de carga): `>> (no se pudo generar el esquema)`,
porque la síntesis falla como en el paso 5. La placa funciona igual.

En la página: pulsa **r** (reset) un momento y pon **e** a `1`. En **SALIDAS**, `q` cuenta de 0 a 20 a
cámara lenta y `s` se enciende de 15 a 20. Cuando `q` pase de 15, pon **e** a `0`: el valor de `s` aparece
como `X` y su traza en el **Osciloscopio** se pinta en rojo. Para la placa con `Ctrl+C` y vuelve a la carpeta:

```bash
# Vuelve a la carpeta del ejercicio
cd ejercicios/M07-02-revisar-y-mejorar
```

### 8 — Mejora 1: un solo driver

Primero el fallo, con el testbench en rojo; después, el orden, con el testbench en verde. Quita las dos
asignaciones a `s` del proceso: `s` se queda con un solo driver, `s <= tmp and e`. En `avisador.vhd`, el
proceso queda así:

```vhdl
  process(x2)
  begin
    if x2 >= 15 then
      tmp <= '1';
    elsif x2 = 0 then
      tmp <= '0';
    end if;
  end process;
```

Regresión:

```bash
ghdl -i --std=08 --workdir=build *.vhd
```

```bash
ghdl -m --std=08 --workdir=build avisador_tb
```

```bash
ghdl -r --std=08 --workdir=build avisador_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

¿Qué dice ahora la síntesis?

```bash
ghdl --synth --std=08 --workdir=build --out=verilog avisador > build/avisador.v
echo $?
```

**Resultado esperado:**

```text
../../src/ieee2008/numeric_std-body.vhdl:1721:7:@0ms:(assertion warning): NUMERIC_STD.">=": metavalue detected, returning FALSE
../../src/ieee2008/numeric_std-body.vhdl:1873:7:@0ms:(assertion warning): NUMERIC_STD."=": metavalue detected, returning FALSE
avisador_tb.vhd:76:5:@18795ns:(report note): avisador: 39 casos OK
simulation finished @18795ns
0
avisador.vhd:48:3:error: latch infered for net "tmp" (use --latches)
  process(x2)
  ^
1
```

**Cómo se lee:** los 39 casos pasan, también los 14 nuevos. La síntesis ya solo protesta por el latch de
`tmp`. **Una señal, un solo sitio que la escribe.**

### 9 — Mejora 2: quitar el latch

Mira primero qué latch es. Con `--latches`, [GHDL](../glosario/01-diseno-digital.md#ghdl) acepta sintetizarlo; con `--out=raw` enseña su netlist
interna, donde cada celda dice qué es.

```bash
# Sintetiza aceptando latches y busca la celda $dlatch en la netlist interna
ghdl --synth --std=08 --workdir=build --latches --out=raw avisador | grep -B1 'dlatch'
```

**Resultado esperado:**

```text
    \tmp:$o{n9w1} := $signal{i8} (
      .$i{p8}: %51:$q{n48w1} := $dlatch{i47} (
```

`tmp` sale de un `$dlatch`: una memoria que copia su entrada mientras su habilitación vale 1 y la guarda
cuando vale 0. Aquí la «habilitación» es `x2 >= 15 or x2 = 0`: entre 1 y 14, `tmp` recuerda el último valor.
En simulación da lo mismo que una comparación, porque la cuenta siempre pasa por 0 antes de llegar a 1; en
un chip, un latch sin reloj es frágil y las herramientas de tiempos no lo controlan.

> [!WARNING]
> No busques el latch en el esquema de [Yosys](../glosario/01-diseno-digital.md#yosys) de este diseño: el Verilog que escribe `ghdl --synth` describe
> el latch de una forma que Yosys no reconoce, y lo dibuja como un cable. El detector fiable es el error
> `latch infered` de `ghdl --synth`.

Lo que se quiere es `tmp = 1` desde 15 y `0` por debajo: una comparación con las dos ramas. Sustituye el
proceso entero por una [asignación concurrente](../glosario/02-lenguaje-vhdl.md#asignacion-concurrente):

```vhdl
  tmp <= '1' when x2 >= 15 else '0';
```

Regresión:

```bash
ghdl -i --std=08 --workdir=build *.vhd
```

```bash
ghdl -m --std=08 --workdir=build avisador_tb
```

```bash
ghdl -r --std=08 --workdir=build avisador_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

La síntesis, ya sin errores:

```bash
ghdl --synth --std=08 --workdir=build --out=verilog avisador > build/avisador.v
echo $?
```

Celdas del circuito:

```bash
yosys -p "read_verilog build/avisador.v; proc; opt; clean -purge; stat" | sed -n '/Number of cells/,/sdffe/p'
```

**Resultado esperado:**

```text
../../src/ieee2008/numeric_std-body.vhdl:1721:7:@0ms:(assertion warning): NUMERIC_STD.">=": metavalue detected, returning FALSE
avisador_tb.vhd:76:5:@18795ns:(report note): avisador: 39 casos OK
simulation finished @18795ns
0
0
   Number of cells:                 13
     $add                            2
     $and                            1
     $eq                             2
     $ge                             1
     $mux                            3
     $reduce_or                      1
     $sdff                           2
     $sdffe                          1
```

**Cómo se lee:** 39 casos OK y la síntesis termina con 0. Hay un aviso de metavalor menos: ya no se compara
`x2 = 0`. Las 13 celdas son lo que describe el diseño: dos sumadores (`x1 + 1`, `x2 + 1`), dos
comparaciones de igualdad (`= 49`, `= 20`), una `>=` (`>= 15`), la AND de `s`, [multiplexores](../glosario/03-combinacional.md#multiplexor) y tres
[registros](../glosario/04-secuencial.md#registro) (`$sdff`: [flip-flop](../glosario/04-secuencial.md#flip-flop-d) con reset síncrono; `$sdffe`: además con enable, el de `x2`).

### 10 — Mejora 3: nombres con significado

Con el testbench en verde, se ordena. Cambia los nombres de dentro y los de los puertos:

| Antes | Después | Por qué |
|-------|---------|---------|
| `r`, `e`, `q`, `s` | `rst`, `en`, `cuenta`, `aviso` | Lo que son para quien usa el bloque |
| `x1` | `ciclos_r` | Ciclos contados; `_r`: registrado (flip-flop) |
| `x2` | `cuenta_r` | La cuenta; registrada |
| `t` | `tick` | El enable de cada paso |
| `tmp` | `por_encima` | `cuenta_r >= 15` |
| `architecture a`, procesos sin etiqueta | `architecture rtl`, `registros:` | Se ven en el árbol, en Surfer y en los mensajes |

Sustituye `avisador.vhd` entero por esta versión:

```vhdl
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity avisador is
  port (
    clk    : in  std_logic;
    rst    : in  std_logic;
    en     : in  std_logic;
    cuenta : out std_logic_vector(4 downto 0);
    aviso  : out std_logic
  );
end entity avisador;

architecture rtl of avisador is
  signal ciclos_r   : integer range 0 to 49;
  signal cuenta_r   : unsigned(4 downto 0);
  signal tick       : std_logic;
  signal por_encima : std_logic;
begin

  registros: process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        ciclos_r <= 0;
        cuenta_r <= (others => '0');
        tick     <= '0';
      else
        tick <= '0';
        if ciclos_r = 49 then
          ciclos_r <= 0;
          tick     <= '1';
        else
          ciclos_r <= ciclos_r + 1;
        end if;
        if tick = '1' then
          if cuenta_r = 20 then
            cuenta_r <= (others => '0');
          else
            cuenta_r <= cuenta_r + 1;
          end if;
        end if;
      end if;
    end if;
  end process registros;

  por_encima <= '1' when cuenta_r >= 15 else '0';

  cuenta <= std_logic_vector(cuenta_r);
  aviso  <= por_encima and en;

end architecture rtl;
```

Lanza la regresión **sin tocar el testbench**.

Regresión:

```bash
ghdl -i --std=08 --workdir=build *.vhd
```

```bash
ghdl -m --std=08 --workdir=build avisador_tb
echo $?
```

**Resultado esperado:**

```text
avisador_tb.vhd:25:27:error: no declaration for "r"
    port map (clk => clk, r => rst, e => en, q => cuenta, s => aviso);
                          ^
avisador_tb.vhd:25:37:error: no declaration for "e"
    port map (clk => clk, r => rst, e => en, q => cuenta, s => aviso);
                                    ^
avisador_tb.vhd:25:46:error: no declaration for "q"
    port map (clk => clk, r => rst, e => en, q => cuenta, s => aviso);
                                             ^
avisador_tb.vhd:25:59:error: no declaration for "s"
    port map (clk => clk, r => rst, e => en, q => cuenta, s => aviso);
                                                          ^
1
```

**Cómo se lee:** los nombres internos se cambian sin que nadie lo note; los **puertos** son el contrato del
bloque, y cambiarlos rompe a todos los que lo usan: aquí, el `port map` del testbench (y el `placa.yaml`).
Cambia solo la línea 25 de `avisador_tb.vhd`, la parte izquierda de cada `=>`:

```vhdl
    port map (clk => clk, rst => rst, en => en, cuenta => cuenta, aviso => aviso);
```

Regresión:

```bash
ghdl -i --std=08 --workdir=build *.vhd
```

```bash
ghdl -m --std=08 --workdir=build avisador_tb
```

```bash
ghdl -r --std=08 --workdir=build avisador_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
../../src/ieee2008/numeric_std-body.vhdl:1721:7:@0ms:(assertion warning): NUMERIC_STD.">=": metavalue detected, returning FALSE
avisador_tb.vhd:76:5:@18795ns:(report note): avisador: 39 casos OK
simulation finished @18795ns
0
```

Los casos del testbench no han cambiado: solo cómo se conecta.

### 11 — Mejora 4: generics en lugar de números mágicos

`49`, `20` y `15` son decisiones de diseño escondidas en el código. Conviértelas en **generics** con
nombre, [valor por defecto](../glosario/03-combinacional.md#valor-por-defecto) y comentario. Sustituye la entidad por esta (los puertos no cambian):

```vhdl
entity avisador is
  generic (
    CICLOS_POR_PASO : positive := 50;   -- ciclos de reloj entre dos pasos de la cuenta
    CUENTA_MAX      : natural  := 20;   -- último valor de la cuenta; después vuelve a 0
    UMBRAL          : natural  := 15    -- desde este valor (incluido) se avisa
  );
  port (
    clk    : in  std_logic;
    rst    : in  std_logic;
    en     : in  std_logic;
    cuenta : out std_logic_vector(4 downto 0);
    aviso  : out std_logic
  );
end entity avisador;
```

Y en la arquitectura, cambia cada número por su generic:

| Línea de antes | Línea de ahora |
|----------------|----------------|
| `signal ciclos_r : integer range 0 to 49;` | `signal ciclos_r : integer range 0 to CICLOS_POR_PASO - 1;` |
| `if ciclos_r = 49 then` | `if ciclos_r = CICLOS_POR_PASO - 1 then` |
| `if cuenta_r = 20 then` | `if cuenta_r = CUENTA_MAX then` |
| `por_encima <= '1' when cuenta_r >= 15 else '0';` | `por_encima <= '1' when cuenta_r >= UMBRAL else '0';` |

Regresión:

```bash
ghdl -i --std=08 --workdir=build *.vhd
```

```bash
ghdl -m --std=08 --workdir=build avisador_tb
```

```bash
ghdl -r --std=08 --workdir=build avisador_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

**Resultado esperado:**

```text
../../src/ieee2008/numeric_std-body.vhdl:1721:7:@0ms:(assertion warning): NUMERIC_STD.">=": metavalue detected, returning FALSE
avisador_tb.vhd:76:5:@18795ns:(report note): avisador: 39 casos OK
simulation finished @18795ns
0
```

`49` era «50 ciclos menos uno»: ahora lo dice el código. Y quien instancie el avisador puede pedir otro
umbral con `generic map` sin tocar este fichero (lo pruebas en [Experimenta](#experimenta)).

### 12 — Mejora 5: dos funciones, dos entidades

El proceso `registros` hace dos cosas: fabricar el tiempo (`ciclos_r`, `tick`) y contar pasos (`cuenta_r`).
La primera es un divisor que sirve para cualquier diseño con un reloj: se separa en su propia entidad,
`base_tiempos`, con su propio testbench. Copia los dos ficheros de la solución:

```bash
# La base de tiempos (con su cabecera) y su testbench, que la prueba sola con CICLOS = 5
cp solucion/base_tiempos.vhd solucion/base_tiempos_tb.vhd .
```

Abre [`solucion/base_tiempos.vhd`](../../ejercicios/M07-02-revisar-y-mejorar/solucion/base_tiempos.vhd): es el
divisor de antes, con `CICLOS` como generic. Ahora `avisador` la [instancia](../glosario/07-buenas-practicas.md#instancia) y se queda solo con el contador
y el [comparador](../glosario/03-combinacional.md#comparador). Sustituye la **arquitectura** de `avisador.vhd` por esta:

```vhdl
architecture rtl of avisador is
  signal tick       : std_logic;                     -- enable: '1' un ciclo de cada CICLOS_POR_PASO
  signal cuenta_r   : unsigned(cuenta'range);        -- registro de la cuenta
  signal por_encima : std_logic;                     -- cuenta_r >= UMBRAL
begin

  assert CUENTA_MAX < 2**cuenta'length
    report "avisador: CUENTA_MAX=" & to_string(CUENTA_MAX) & " no cabe en "
         & to_string(cuenta'length) & " bits"
    severity failure;

  base: entity work.base_tiempos                     -- primera función: el tiempo
    generic map (CICLOS => CICLOS_POR_PASO)
    port map (clk => clk, rst => rst, tick => tick);

  contador: process(clk)                             -- segunda función: contar pasos
  begin
    if rising_edge(clk) then
      if rst = '1' then
        cuenta_r <= (others => '0');
      elsif tick = '1' then                          -- solo avanza con el enable
        if cuenta_r = CUENTA_MAX then
          cuenta_r <= (others => '0');
        else
          cuenta_r <= cuenta_r + 1;
        end if;
      end if;
    end if;
  end process contador;

  -- Comparador: combinacional con las dos ramas (when ... else), sin latch
  por_encima <= '1' when cuenta_r >= UMBRAL else '0';

  -- Salidas: cada una se escribe en UN solo sitio
  cuenta <= std_logic_vector(cuenta_r);
  aviso  <= por_encima and en;

end architecture rtl;
```

El `assert` de arriba no es de un testbench: forma parte del diseño y comprueba un **supuesto** al
elaborar (que `CUENTA_MAX` cabe en los 5 bits de `cuenta`). Lanza la regresión de las **dos** piezas.

Regresión: el avisador y la base de tiempos, cada uno con su testbench.

```bash
ghdl -i --std=08 --workdir=build *.vhd
```

```bash
ghdl -m --std=08 --workdir=build avisador_tb
```

```bash
ghdl -r --std=08 --workdir=build avisador_tb --assert-level=error --wave=build/wave.ghw
echo $?
```

```bash
ghdl -m --std=08 --workdir=build base_tiempos_tb
```

```bash
ghdl -r --std=08 --workdir=build base_tiempos_tb --assert-level=error
echo $?
```

**Resultado esperado:**

```text
../../src/ieee2008/numeric_std-body.vhdl:1721:7:@0ms:(assertion warning): NUMERIC_STD.">=": metavalue detected, returning FALSE
avisador_tb.vhd:76:5:@18795ns:(report note): avisador: 39 casos OK
simulation finished @18795ns
0
base_tiempos_tb.vhd:45:5:@225ns:(report note): base_tiempos (CICLOS=5): 3 ticks OK
simulation finished @225ns
0
```

**Cómo se lee:** el avisador sigue cumpliendo sus 39 casos, y la base de tiempos se prueba **sola**, con un
divisor de 5 para que quepa entera en las ondas: [tick](../glosario/04-secuencial.md#tick) de un ciclo (10 ns) cada 5 ciclos (50 ns). El
circuito es el mismo que antes, ahora en dos módulos:

```bash
# Celdas por módulo
ghdl --synth --std=08 --workdir=build --out=verilog avisador > build/avisador.v
yosys -p "read_verilog build/avisador.v; hierarchy -top avisador; proc; opt; clean -purge; stat" | sed -n '/design hierarchy/,/sdffe/p'
```

```text
=== design hierarchy ===

   avisador                          1
     base_tiempos_50                 1

   Number of wires:                 19
   Number of wire bits:             67
   Number of public wires:          18
   Number of public wire bits:      66
   Number of memories:               0
   Number of memory bits:            0
   Number of processes:              0
   Number of cells:                 13
     $add                            2
     $and                            1
     $eq                             2
     $ge                             1
     $mux                            3
     $reduce_or                      1
     $sdff                           2
     $sdffe                          1
```

Las mismas 13 celdas del paso 9. `base_tiempos_50` es `base_tiempos` con `CICLOS = 50`: cada valor de
generic da un módulo distinto.

### 13 — Mejora 6: la cabecera de documentación

Lo último es contar, arriba del fichero, lo que el código no dice: qué hace, qué significa cada generic y
cada puerto, qué se supone y qué tiempos tiene. Pega esta cabecera al principio de `avisador.vhd`, antes
de `library ieee;`:

```vhdl
--------------------------------------------------------------------------------
-- avisador: cuenta pasos de 0 a CUENTA_MAX (y vuelve a 0) y enciende un aviso
--           cuando la cuenta llega a UMBRAL, si la habilitación está activa.
--
-- Estructura: base_tiempos (un tick cada CICLOS_POR_PASO ciclos)
--             + contador de pasos + comparador con UMBRAL.
-- Generics:  CICLOS_POR_PASO  ciclos de reloj entre dos pasos de la cuenta
--            CUENTA_MAX       último valor de la cuenta; después vuelve a 0
--            UMBRAL           desde este valor (incluido) se avisa
-- Puertos:   clk     reloj del sistema
--            rst     reset síncrono, activo a nivel alto: cuenta a 0
--            en      habilitación del aviso ('0': nunca avisa; la cuenta sigue)
--            cuenta  valor actual de la cuenta (0..CUENTA_MAX)
--            aviso   '1' si cuenta >= UMBRAL y en = '1' (combinacional)
-- Supuestos: CUENTA_MAX cabe en los 5 bits de cuenta (lo comprueba un assert).
-- Tiempos:   a 100 MHz y con CICLOS_POR_PASO = 50, la cuenta avanza cada 500 ns.
-- Necesita:  base_tiempos.vhd analizado ANTES que este fichero.
-- Se prueba con avisador_tb.vhd (y base_tiempos con base_tiempos_tb.vhd).
--------------------------------------------------------------------------------
```

Ya en la cabecera de la entidad, los comentarios de los generics sobran (los dice la cabecera); quítalos si
quieres que quede como [`solucion/avisador.vhd`](../../ejercicios/M07-02-revisar-y-mejorar/solucion/avisador.vhd).
La línea `Necesita:` es la que salva a quien analice a mano. Compruébalo con una [librería](../glosario/01-diseno-digital.md#libreria-work) vacía y el
orden equivocado:

```bash
# Librería aparte y vacía; primero el avisador, después lo que necesita
rm -rf build2 && mkdir build2
ghdl -a --std=08 --workdir=build2 avisador.vhd base_tiempos.vhd
echo $?
rm -rf build2
```

**Resultado esperado:**

```text
avisador.vhd:50:21:error: unit "base_tiempos" not found in library "work"
  base: entity work.base_tiempos                     -- primera función: el tiempo
                    ^
1
```

Con `ghdl -m` (la regresión) no pasa: busca el orden solo. La cabecera es para las personas.

### 14 — La regresión del curso

Has cambiado el diseño seis veces y has lanzado la regresión después de cada cambio. El curso trae esa
misma idea para todos los ejercicios a la vez: cada testbench de `ejercicios/` tiene que pasar (también con
`solucion/` copiada encima). Lánzala desde la raíz para este ejercicio.

Vuelve a la raíz del repositorio:

```bash
cd /workspaces/vhdl-diseno-digital-101
```

Prueba los ejercicios cuyo nombre contiene M07-02:

```bash
scripts/probar-curso.sh M07-02
```

Ficha: [`scripts/probar-curso.sh` y `make test`](../comandos-lab.md#probar-curso-sh).

**Resultado esperado:**

```text
OK     dado         ejercicios/M07-02-revisar-y-mejorar
OK     solucion     ejercicios/M07-02-revisar-y-mejorar
```

`dado` es tu carpeta tal como está ahora (tus seis mejoras, con los dos testbenches); `solucion`, la misma
carpeta con `solucion/` copiada encima. Para todo el curso, `make test` (o `scripts/probar-curso.sh` sin
filtro): es lo que se lanza **antes y después** de cada cambio en un proyecto real, y lo que debería ir en
cada commit.

### 15 — La versión mejorada en la placa

Al cambiar los puertos (paso 10), `placa.yaml` también se quedó viejo: usa `r`, `e`, `q` y `s`. Copia el de
la solución, que usa los nombres nuevos, y monta la placa.

`placa.yaml` con los puertos nuevos (rst, en, cuenta, aviso):

```bash
cp ejercicios/M07-02-revisar-y-mejorar/solucion/placa.yaml ejercicios/M07-02-revisar-y-mejorar/
```

Monta el avisador mejorado en la placa virtual:

```bash
scripts/placa.sh ejercicios/M07-02-revisar-y-mejorar
```

**Resultado esperado:** la placa arranca sin `(no se pudo generar el esquema)`. Pulsa **rst**, pon **en** a
`1` y espera a que `cuenta` llegue a 15: `aviso` se enciende. Pon **en** a `0`: `aviso` se apaga (`0`, no `X`)
y `cuenta` sigue hasta 20. En **Esquema sintetizado (Yosys)** aparece la caja `base` de `base_tiempos` junto
al contador y el comparador. Para la placa con `Ctrl+C`.

## Comprueba tu entendimiento

**La síntesis como revisor**
En la versión final, sintetiza el avisador (`ghdl --synth --std=08 --workdir=build --out=verilog avisador > build/avisador.v; echo $?`).
→ Sin ningún mensaje y código 0: ni latch ni doble driver.

**Dónde estaba el doble driver**
Busca en el diseño heredado, tal como está en el repositorio, todas las líneas que escriben `s`:

```bash
# El avisador original (el del último commit) y las líneas que asignan s
git show HEAD:ejercicios/M07-02-revisar-y-mejorar/avisador.vhd | grep -n "s *<="
```

→ Tres líneas, en dos sitios distintos (el proceso y la asignación concurrente):

```text
52:      s   <= '1';
55:      s   <= '0';
60:  s <= tmp and e;
```

**Cada pieza, su testbench**
Simula `base_tiempos_tb` (`ghdl -m … base_tiempos_tb` y `ghdl -r … base_tiempos_tb --assert-level=error`).
→ `base_tiempos (CICLOS=5): 3 ticks OK`: la pieza se prueba sin el avisador.

## Investiga

¿De dónde salen los avisos `metavalue detected` del instante 0? Abre `build/wave.ghw` en Surfer, añade `clk`,
`rst` y, bajando por **Scopes** a `avisador_tb` → `dut`, la señal `cuenta_r` (formato **Binary**). Pon el cursor
en 0 ns: `cuenta_r` vale `UUUUU` hasta el primer flanco de `clk` con `rst = '1'` (a los 5 ns). El comparador
`cuenta_r >= UMBRAL` se evalúa en 0 ns con `UUUUU` y `numeric_std` avisa de que no puede comparar. Es un
aviso, no un error: el diseño solo tiene valor después del reset, y el testbench no comprueba nada antes.

Después, busca en el paso 3 y en el paso 9 cuántos avisos había: dos y luego uno. ¿Cuál desapareció y por qué?
(Pista: ¿qué comparación ya no existe sin el latch?)

## Experimenta

**Otro umbral sin tocar el diseño.** En `avisador_tb.vhd`, añade un `generic map` a la instancia:

```vhdl
  dut: entity work.avisador
    generic map (UMBRAL => 10)
    port map (clk => clk, rst => rst, en => en, cuenta => cuenta, aviso => aviso);
```

Predice: ¿qué caso falla primero? Lanza la regresión.

**Resultado esperado:**

```text
../../src/ieee2008/numeric_std-body.vhdl:1721:7:@0ms:(assertion warning): NUMERIC_STD.">=": metavalue detected, returning FALSE
avisador_tb.vhd:34:7:@5275ns:(assertion error): en=1: se esperaba cuenta=10 aviso=0 pero el circuito da cuenta=10 aviso=1
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

El diseño obedece al generic (avisa desde 10) y el testbench, que espera 15, lo marca. El generic cambia el
diseño; la especificación es la que es.

**Un supuesto que no se cumple.** Cambia el `generic map` por `generic map (CUENTA_MAX => 40)` y lanza la
regresión.

```text
avisador.vhd:45:3:@0ms:(assertion failure): avisador: CUENTA_MAX=40 no cabe en 5 bits
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

El `assert` del diseño para la simulación en 0 ms, antes de que la cuenta se desborde en silencio. Quita el
`generic map` para dejar el testbench como estaba.

## Reto

### 1 — ¿Aceptas este cambio?

**La situación:** con tu versión mejorada en verde, un compañero propone escribir la salida `aviso` dentro de
un proceso «para que quede como el resto»:

```vhdl
  salida: process(por_encima)
  begin
    aviso <= por_encima and en;
  end process salida;
```

**Qué haces:** sustituye la línea `aviso <= por_encima and en;` de `avisador.vhd` por ese proceso, lanza la
regresión del paso 6 y después `ghdl --synth`. Decide si lo aceptas y, si no, arréglalo sin volver a la
línea concurrente.

**Pistas:** mira qué señales **lee** el proceso y cuáles están en su [lista de sensibilidad](../glosario/03-combinacional.md#lista-de-sensibilidad). En [VHDL-2008](../glosario/02-lenguaje-vhdl.md#vhdl-2008)
existe `process(all)`.

**Lo que buscas:** entender por qué falla y dejar el proceso con `39 casos OK`.

<details>
<summary>Ver solución</summary>

Con `process(por_encima)`:

```text
../../src/ieee2008/numeric_std-body.vhdl:1721:7:@0ms:(assertion warning): NUMERIC_STD.">=": metavalue detected, returning FALSE
avisador_tb.vhd:33:7:@18785ns:(assertion error): en=1: se esperaba cuenta=16 aviso=1 pero el circuito da cuenta=16 aviso=0
ghdl:error: assertion failed
ghdl:error: simulation failed
1
```

y `ghdl --synth` termina con 0, sin decir nada. El proceso lee `en`, pero solo se despierta cuando cambia
`por_encima`: al volver a poner `en = '1'` con la cuenta en 16, nadie lo reevalúa y `aviso` se queda en `0`.
La síntesis ignora la lista de sensibilidad y dibuja una AND, así que **el chip funcionaría y la simulación
no**: simulación y síntesis ya no describen lo mismo. El arreglo es que la lista tenga todo lo que se lee:

```vhdl
  salida: process(all)
  begin
    aviso <= por_encima and en;
  end process salida;
```

```text
../../src/ieee2008/numeric_std-body.vhdl:1721:7:@0ms:(assertion warning): NUMERIC_STD.">=": metavalue detected, returning FALSE
avisador_tb.vhd:76:5:@18795ns:(report note): avisador: 39 casos OK
simulation finished @18795ns
0
```

Lo ha cazado el caso que añadiste en el paso 6 (`en` vuelve a `1` y se comprueba al momento). **La regla:** en
un proceso combinacional, todo lo que se lee va en la lista de sensibilidad (o `process(all)`); y una
asignación concurrente no tiene lista que olvidar.

</details>

## Errores frecuentes

| Síntoma | Causa probable | Cómo arreglarlo |
|---------|----------------|-----------------|
| `aviso=X` en el testbench, o `X` y traza roja en la placa | Dos drivers en la misma señal (`multiple assignments` en `ghdl --synth`) | Que la señal se escriba en un solo sitio |
| `latch infered for net "…" (use --latches)` | Proceso combinacional que no asigna en todas las ramas | `else` en cada `if`, o `when … else` concurrente |
| `no declaration for "r"` en el `port map` del testbench | Has renombrado los puertos del diseño | Cambia la parte izquierda de cada `=>` del `port map` |
| `unit "base_tiempos" not found in library "work"` | `avisador.vhd` analizado antes que `base_tiempos.vhd` (o no has copiado `base_tiempos.vhd`) | `cp solucion/base_tiempos.vhd .` y analiza de abajo arriba, o usa `ghdl -i` + `ghdl -m` |
| `assertion failure … no cabe en 5 bits` | `CUENTA_MAX` mayor que 31 en un `generic map` | Un valor que quepa, o un puerto más ancho |
| La placa no arranca tras el paso 10 | `placa.yaml` sigue con `r`, `e`, `q`, `s` | Copia `solucion/placa.yaml` |
| Falla un caso después de un cambio «solo de nombres» | Algo más cambió sin querer | La regresión de cada paso lo dice; deshaz el último cambio y repítelo |

## Conclusiones

### Qué es revisar un diseño

Mirar un diseño que «funciona» con tres ojos: la **lista de comprobación** (lo que se ve leyendo), las
**herramientas** (`ghdl --synth`: latch, doble driver) y el **testbench ampliado** (el caso que nadie probó).
Mejorar es cambiarlo en pasos pequeños con la regresión en verde después de cada uno.

### Cómo debe ser

| Requisito | En el lab |
|-----------|-----------|
| Una señal, un solo driver | `aviso <= por_encima and en;` y nada más escribe `aviso` |
| Combinacional sin latch | `por_encima <= '1' when cuenta_r >= UMBRAL else '0';` |
| Nombres con significado y sufijos | `rst`, `en`, `cuenta`, `aviso`; `cuenta_r`, `ciclos_r` |
| Generics en lugar de números mágicos | `CICLOS_POR_PASO`, `CUENTA_MAX`, `UMBRAL` |
| Una función, una entidad, con su testbench | `base_tiempos` + `base_tiempos_tb`; `avisador` + `avisador_tb` |
| Cabecera: qué hace, puertos, generics, supuestos, tiempos | La de `avisador.vhd`, con `Necesita:` |
| Regresión en cada cambio | `ghdl -i` + `ghdl -m` + `ghdl -r`; `scripts/probar-curso.sh M07-02` |

### Dónde se rompe y cómo lo has detectado

| Fallo | Cómo lo has visto | Qué provoca |
|-------|-------------------|-------------|
| Doble driver en `s` | `multiple assignments for "s"`; caso nuevo con `en = '0'`: `aviso=X` | Dos salidas peleando por un cable; solo en el caso no probado |
| Latch en `tmp` | `latch infered for net "tmp"`; `$dlatch` en la netlist (`--out=raw`) | Memoria sin reloj; en simulación no se nota |
| Puertos renombrados | `no declaration for "r"` en el `port map` | Rompe a todos los que usan el bloque |
| Lista de sensibilidad incompleta (reto) | El testbench ampliado falla; `ghdl --synth` no dice nada | Simulación y chip distintos |

### Cómo se perfecciona

En un equipo, la revisión se hace sobre cada cambio (commits pequeños, uno por mejora), con una lista de
comprobación común, un estilo común (una herramienta como VSG lo comprueba sola) y la regresión
automática (`make test`) antes de aceptarlo. Cada fallo encontrado se convierte en un caso nuevo del
testbench, para que no vuelva.

### En una frase

> 🔑 Un testbench que pasa solo dice que pasan sus casos: revisa con la lista y con la síntesis, añade el caso que falta, y mejora en pasos pequeños con la regresión en verde.
