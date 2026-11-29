# Historia y conceptos de VHDL

[← Página anterior](README.md) · [Siguiente página →](01-lab-entity-y-architecture.md)

VHDL es un **[lenguaje de descripción hardware](../glosario/02-lenguaje-vhdl.md#hdl)**: con él se escribe cómo es un circuito digital para
documentarlo, simularlo y, al final, convertirlo en puertas y [flip-flops](../glosario/04-secuencial.md#flip-flop-d) dentro de una FPGA o un chip.
Se parece a un lenguaje de programación, y esa es justo la trampa: casi todos los errores del
principio vienen de leerlo como un programa. Esta página cuenta de dónde viene, qué piezas tiene un
diseño y qué hace cada herramienta del curso con él.

## De dónde viene VHDL

A principios de los años 80, el Departamento de Defensa de Estados Unidos (DoD) financiaba el programa
**VHSIC** (*Very High Speed Integrated Circuits*) para fabricar circuitos integrados más rápidos. Cada
proveedor documentaba sus chips a su manera y, cuando un componente quedaba obsoleto, nadie podía
rehacerlo con seguridad. El DoD pidió un lenguaje común para **describir** el hardware con precisión:
así nació el *VHSIC Hardware Description Language*, VHDL.

El lenguaje se pensó en tres usos, que llegaron en este orden:

| Uso | Qué significa | En el curso |
|-----|---------------|-------------|
| **Documentar** | Una descripción exacta, legible por personas y máquinas, de lo que hace un circuito | La [entity](../glosario/02-lenguaje-vhdl.md#entity) y sus comentarios |
| **Simular** | Ejecutar la descripción en un ordenador para ver qué haría el circuito | [GHDL](../glosario/01-diseno-digital.md#ghdl) y los [testbenches](../glosario/01-diseno-digital.md#testbench) |
| **Sintetizar** | Convertir la descripción en un circuito real de puertas y flip-flops | `ghdl --synth` y [Yosys](../glosario/01-diseno-digital.md#yosys) |

El IEEE lo convirtió en estándar, el **[IEEE 1076](../glosario/02-lenguaje-vhdl.md#vhdl-2008)**, y lo ha revisado varias veces:

| Versión | Qué aportó, en lo que afecta al curso |
|---------|----------------------------------------|
| **1076-1987** | La primera norma |
| **1076-1993** | La revisión que se generalizó; durante años, «VHDL» a secas |
| **2002** | Ajustes menores |
| **2008** | La que usa el curso (`--std=08`): leer las salidas desde dentro, `to_string`, `std.env.finish`, `process(all)`… |
| **2019** | Las últimas mejoras; las herramientas todavía la soportan a medias |

Con los años apareció otro lenguaje con el mismo objetivo, **Verilog**, y hoy conviven los dos:

| | VHDL | Verilog |
|---|------|---------|
| Origen | DoD de EE. UU., años 80 | Industria (Gateway Design Automation), 1984 |
| Estilo | Verboso, [tipado fuerte](../glosario/02-lenguaje-vhdl.md#tipado-fuerte): no mezcla tipos sin una conversión explícita | Compacto, tipado débil: convierte por su cuenta |
| Dónde se usa más | Europa, defensa, aeroespacial, industria | EE. UU., diseño de chips (ASIC) |
| Ventaja | El compilador detecta muchos errores antes de simular | Se escribe menos |

El tipado fuerte de VHDL se nota desde el primer día: si mezclas un bit con un vector, no analiza.
Molesta al principio y ahorra horas después.

## Describir hardware, no programar

Un programa es una lista de instrucciones que un procesador ejecuta **una detrás de otra**. Una
descripción VHDL es un **plano**: dice qué puertas hay y cómo están conectadas. No hay procesador que
la recorra.

```vhdl
s    <= a xor b;
cout <= a and b;
```

Estas dos líneas no se «ejecutan» en orden: son dos puertas soldadas en la placa, funcionando **a la
vez y siempre**. Si `a` cambia, `s` y `cout` cambian. Da igual cuál escribas primero.

> [!IMPORTANT]
> **[Concurrencia](../glosario/02-lenguaje-vhdl.md#asignacion-concurrente): todo funciona a la vez.** Las sentencias de una [architecture](../glosario/02-lenguaje-vhdl.md#architecture) son concurrentes: el
> orden de las líneas no importa. Solo dentro de un `process` (M03) las sentencias se leen en orden, y
> aun así el proceso entero es una pieza más que funciona en paralelo con las demás.

| Pensamiento de programa | Pensamiento de hardware |
|-------------------------|-------------------------|
| «Primero calculo `s`, luego `cout`» | `s` y `cout` son dos puertas que existen a la vez |
| «Una [variable](../glosario/03-combinacional.md#variable) guarda un valor» | Una señal es un cable: tiene un valor en cada instante |
| «El bucle se repite N veces» | Un bucle se despliega en N copias del circuito |
| «Si una función tarda, espero» | Cada puerta tiene su retardo; el reloj marca cuándo se mira el resultado |

## Las unidades de diseño

Un fichero VHDL contiene **unidades de diseño**. En este módulo aparecen dos; la tercera, más adelante.

| Unidad | Qué es | Ejemplo |
|--------|--------|---------|
| `entity` | La caja vista desde fuera: nombre y patillas (`port`) | `entity semisumador is port (a, b : in std_logic; …)` |
| `architecture` | Lo de dentro de una entity. Puede haber varias, con nombre | `architecture rtl of semisumador is … begin … end` |
| `package` | Declaraciones compartidas: tipos, constantes, funciones | `ieee.std_logic_1164`, `ieee.numeric_std` |

```vhdl
library ieee;                    -- la librería del estándar IEEE
use ieee.std_logic_1164.all;     -- hace visibles std_logic y std_logic_vector

entity puerta is                 -- las patillas
  port (a, b : in std_logic; y : out std_logic);
end entity puerta;

architecture rtl of puerta is    -- lo de dentro
  -- zona de declaraciones: cables internos, constantes, tipos
begin
  y <= a and b;                  -- sentencias concurrentes
end architecture rtl;
```

### La librería `work` es implícita

Lo que tú escribes va a una [librería](../glosario/01-diseno-digital.md#libreria-work) llamada `work`. No hay que declararla ni importarla. Cuando un
testbench escribe `entity work.semisumador`, no está «importando un fichero»: está pidiendo la entidad
`semisumador` que **ya se analizó** y está apuntada en el catálogo de `work`. Si no se analizó antes,
no existe.

> [!NOTE]
> En un lenguaje de programación, `import modulo` busca un fichero. En VHDL, `work.semisumador` busca
> en lo que el compilador ya ha procesado. Por eso importa el **orden** de análisis: primero lo que se
> usa, después lo que lo usa.

## Analizar, elaborar, simular

GHDL es un **compilador y simulador** de VHDL: traduce tu descripción y la ejecuta en el ordenador. No
es un [emulador](../glosario/01-diseno-digital.md#simular-no-es-emular) de una FPGA: no imita ningún chip concreto, calcula qué haría el circuito descrito. Lo
hace en [tres fases](../glosario/01-diseno-digital.md#flujo-ghdl):

```mermaid
flowchart LR
  F[".vhd"] -->|"ghdl -a<br/>analizar"| W["work<br/>(build/work-obj08.cf)"]
  W -->|"ghdl -e<br/>elaborar"| C["circuito completo"]
  C -->|"ghdl -r<br/>simular"| S["report, assert,<br/>ondas"]
```

| Fase | Comando | Qué hace | Qué deja |
|------|---------|----------|----------|
| Analizar | [`ghdl -a`](../comandos-lab.md#ghdl-a) | Comprueba sintaxis y tipos de cada fichero y apunta sus unidades en `work` | `build/work-obj08.cf` |
| Elaborar | [`ghdl -e`](../comandos-lab.md#ghdl-e) | Parte del testbench, busca en `work` lo que coloca dentro y lo conecta | El circuito listo para simular |
| Simular | [`ghdl -r`](../comandos-lab.md#ghdl-r) | Avanza el tiempo simulado, mueve las señales, ejecuta `report` y `assert` | Mensajes en la terminal y `build/wave.ghw` |

`work-obj08.cf` es un **fichero de texto**: el catálogo de lo analizado (con el backend del curso, GHDL
no genera ficheros objeto). Se puede abrir con `cat` y leer qué entidades y arquitecturas contiene.

El tiempo de la simulación es **simulado**: «10 ns» no son 10 ns de tu reloj, sino una marca que GHDL
avanza cuando todas las señales se han calmado. Las ondas son la **grabación** de esa simulación: [Surfer](../glosario/01-diseno-digital.md#surfer)
las enseña después, no en vivo.

## Simulación frente a síntesis

Todo lo que se puede sintetizar se puede simular, pero no al revés. Parte del lenguaje solo tiene
sentido en el simulador:

| Construcción | ¿Sintetizable? | Por qué |
|--------------|:--------------:|---------|
| `y <= a and b;` | Sí | Es una puerta |
| `signal s1 : std_logic;` | Sí | Es un cable |
| `wait for 10 ns;` | No | Un circuito no sabe esperar «10 ns»; los tiempos se fabrican contando ciclos de reloj |
| `report "…";` | No | Un chip no tiene consola |
| `assert … severity error;` | No (se ignora) | Comprueba en simulación |
| `std.env.finish;` | No | Termina la simulación |

Por eso un **testbench no se sintetiza**: es el banco de pruebas que rodea al circuito, no parte de él.
Si se le pide a GHDL que sintetice el testbench del semisumador, se niega en la primera espera:

```bash
# Desde ejercicios/M02-01-entity-y-architecture, con los dos ficheros analizados
ghdl --synth --std=08 --workdir=build --out=verilog semisumador_tb
```

```text
semisumador_tb.vhd:24:7:error: wait statement not allowed for synthesis
      wait for T;               -- el tiempo solo avanza con wait
      ^
```

(La salida sigue con más errores del mismo tipo.) El diseño, `semisumador`, sí se sintetiza: es lo que
hace la [placa virtual](../placa-virtual.md) para dibujar su esquema.

## El editor y GHDL: dos mundos distintos

En el Codespace hay dos programas que leen tu VHDL, y cada uno encuentra las entidades a su manera:

| | VHDL LS (el editor) | GHDL (la terminal) |
|---|---------------------|--------------------|
| Para qué | Subrayar errores mientras escribes, ir a la definición, ver el tipo al pasar el ratón | Analizar, elaborar, simular, sintetizar |
| Cómo encuentra `work.semisumador` | Por la lista de ficheros de su configuración, `vhdl_ls.toml` | Por lo que **tú has analizado** en `build/` |
| Cuándo se equivoca | Si el fichero no está en esa lista | Si no lo analizaste, o lo analizaste en otro orden |

Que el editor no subraye nada no significa que GHDL vaya a analizarlo, ni al revés. El que manda es
GHDL: lo que no se ha analizado, no existe para la simulación.

Así marca VHDL LS un `;` que falta, sin guardar ni analizar (pasa el ratón por el subrayado):

![VHDL LS subraya el final de una línea sin punto y coma y muestra Expected ';' vhdl ls(syntax_error)](../img/M02-00-vhdl-ls-error.png)

## Tres símbolos que confunden

> [!WARNING]
> **`<=` significa dos cosas.** Al principio de una sentencia, `s <= a xor b;` **asigna** a una señal
> («`s` se conecta a…»). Dentro de una expresión o una condición, `if a <= b then` es **menor o igual**.
> Lo decide la posición, no el símbolo.

> [!NOTE]
> **`:=` es para variables y valores iniciales.** `variable n : integer := 0;`, `n := n + 1;` y
> `signal clk : std_logic := '0';` (el valor con el que empieza la simulación). Las señales se
> asignan con `<=`; las variables, con `:=`.

> [!NOTE]
> **`/=` es «distinto de».** No es `!=` como en otros lenguajes. Y la igualdad es un solo `=`:
> `if a = '1' then`.

| Símbolo | Dónde | Significa |
|---------|-------|-----------|
| `<=` | Inicio de sentencia: `s <= …;` | Asignar a una señal |
| `<=` | Dentro de una expresión: `a <= b` | Menor o igual |
| `:=` | Variables, constantes y valores iniciales | Asignar un valor |
| `=` | Expresión | Igual |
| `/=` | Expresión | Distinto |
| `=>` | `port map (a => x)`, `when … =>` | «Va a» (asociación) |

## Dónde se practica

- Entity y architecture, leer y romper un diseño: [Lab — Entity y architecture](01-lab-entity-y-architecture.md).
- [Señales internas](../glosario/02-lenguaje-vhdl.md#senal-interna) y concurrencia: [Lab — Señales internas y concurrencia](02-lab-senales-internas.md).
- Los tipos de datos con sus valores reales: [Demo — Tipos de datos](03-tipos-de-datos.md).
