# Glosario 4 — Diseño secuencial

[← Hoja anterior](03-combinacional.md) · [Índice del glosario](README.md) · [Siguiente hoja →](05-maquinas-de-estados.md)

Los circuitos con memoria: el reloj y su flanco de subida, el flip-flop D, el registro, el reset y el
enable, el diseño síncrono, el contador y su desbordamiento, y cómo se fabrica el tiempo contando ciclos
(prescaler, tick, generics, PWM) sin crear relojes derivados. Se presentan en M04 y se usan en M05, M06 y M07.

---

<a id="mapa"></a>
## 1. El mapa de familias

✔ = lo usas en el curso · ○ = hermano que no usamos · ✘ = anti-patrón que se ve en un lab.

```text
Reset de un registro
├── ✔ Síncrono: dentro de if rising_edge(clk) ........ M04, M05, M07
└── ○ Asíncrono: antes del rising_edge, process (clk, rst) · reto de M04-01

Cómo hacer que algo dure un tiempo
├── ✔ Contar ciclos del único reloj, con enables ...... M04-03, M05-01 (semáforo), M07-02
│   ├── ✔ Prescaler que da un tick de un ciclo ....... tick_ms, tick_us
│   └── ✔ Generics para escalar el tiempo en el testbench · CICLOS_MS, CICLOS_US
├── ○ Un PLL de la FPGA que fabrica otro reloj de verdad (cuando hace falta otra frecuencia)
├── ✘ rising_edge(tick): un reloj derivado ............ M04-03
└── ✘ wait for 500 ms (solo existe en el testbench, no se sintetiza)

Tipo de la cuenta
├── ✔ unsigned(3 downto 0): desborda solo ............ M04-02
├── ✔ natural range 0 to 15: hay que escribir la vuelta  M04-02
└── ✘ integer sin range: 32 flip-flops ............... M04-02
```

<a id="comparacion-reset"></a>
### Comparación: reset síncrono o asíncrono

| | ✔ Síncrono | ○ Asíncrono |
|--|--|--|
| **Cómo funciona** | `rst` se mira dentro del flanco: actúa en el siguiente `rising_edge(clk)` | Actúa en cuanto `rst` vale 1, sin esperar al reloj |
| **Estructura** | `process (clk)` → `if rising_edge(clk) then if rst = '1' …` | `process (clk, rst)` → `if rst = '1' then … elsif rising_edge(clk) then …` |
| **Cuándo se elige** | Diseños donde todo cambia en el flanco (el criterio del curso) | Cuando la especificación pide reaccionar sin reloj (p. ej. al arrancar la placa) |
| **Qué cuesta** | El reset espera hasta un flanco | Mezclarlos en un diseño; cambia la especificación |
| **En el curso** | `registro4: 7 casos OK` | Reto de M04-01: el testbench lo rechaza en `caso 1` a los 11 ns |

<a id="comparacion-temporizacion"></a>
### Comparación: tick como enable o como reloj

| | ✔ `if tick_ms = '1'` (enable) | ✘ `rising_edge(tick_ms)` (reloj derivado) |
|--|--|--|
| **Cómo funciona** | Todo cambia en el flanco de `clk`; el tick solo dice «en este ciclo, sí» | Un segundo reloj que nace de la lógica y llega más tarde |
| **En el curso** | Primer encendido a los 1000 ns, también tras un reset (M04-03) | 980 ns al arrancar, 1980 ns tras un reset: el reset no actúa |
| **En hardware** | Lo que comprueba el análisis de tiempos | Fallos de tiempos que la simulación no enseña |

---

## 2. Los conceptos

<a id="reloj"></a>
### Reloj

**Qué es:** una señal cuadrada que sube y baja siempre al mismo ritmo. No lleva datos: marca **cuándo** se
mira el resto. Su **periodo** `T` es el tiempo entre dos flancos de subida; su frecuencia, `1/T`.

**En el curso:** `clk` de 20 ns de periodo (50 MHz) en M04; el testbench lo genera con
`clk <= not clk after T / 2 when not fin;` y la placa virtual con `reloj:` en su `placa.yaml`. En una placa
real sale de un cristal de cuarzo o de un oscilador interno.

**Dónde se rompe:** `signal clk : std_logic;` sin `:= '0'` empieza en `'U'`, y `not 'U'` es `'U'`: el reloj
nunca oscila y la simulación acaba con 0 y sin mensajes (M04-01).

**Lo usas en:** <!--usos:reloj-->[M04](../M04-diseno-secuencial/README.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [01-lab](../M04-diseno-secuencial/01-lab-registro.md) · [02-lab](../M04-diseno-secuencial/02-lab-contador.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md) · [M06](../M06-simulacion-y-validacion/README.md) · [00-sim](../M06-simulacion-y-validacion/00-simulacion-y-testbench.md) · [02-lab](../M06-simulacion-y-validacion/02-lab-medir-tiempos.md) · [M07](../M07-buenas-practicas/README.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [flanco de subida](#flanco-de-subida) · [diseño síncrono](#diseno-sincrono)

<a id="flanco-de-subida"></a>
### Flanco de subida (`rising_edge`)

**Qué es:** el instante en que el reloj pasa de `'0'` a `'1'`. `rising_edge(clk)` es verdadero justo entonces;
`falling_edge(clk)` es el de bajada.

**En el curso:** `process (clk)` **despierta** al proceso en los dos flancos e `if rising_edge(clk)` **filtra**
el de subida: hacen falta las dos piezas.

**Dónde se rompe:** sin el `if rising_edge`, el registro cambia también en el flanco de bajada y la síntesis
saca un latch (`latch infered for net "q"`, M04-01). `not rising_edge(clk)` no es el flanco de bajada, es
«cualquier momento que no sea un flanco de subida». Un paso de `'U'` a `'0'` no es flanco de nada.

**Lo usas en:** <!--usos:flanco-de-subida-->[M04](../M04-diseno-secuencial/README.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [01-lab](../M04-diseno-secuencial/01-lab-registro.md) · [02-lab](../M04-diseno-secuencial/02-lab-contador.md) · [02-lab](../M06-simulacion-y-validacion/02-lab-medir-tiempos.md)<!--/usos-->

Relacionado: [lista de sensibilidad](03-combinacional.md#lista-de-sensibilidad) · [flip-flop D](#flip-flop-d)

<a id="flip-flop-d"></a>
### Flip-flop D

**Qué es:** un bit de memoria. En cada flanco de subida, su salida `q` copia lo que vale `d` en ese instante;
el resto del tiempo, `q` no cambia aunque `d` cambie.

**En el curso:** `ffd.vhd` de `ejercicios/M04-00-reloj-y-flip-flops/`. **Todo lo que se asigna dentro de
`if rising_edge(clk)` son flip-flops**: en Yosys aparecen como `$sdff` (con reset síncrono) o `$sdffe`
(además con enable).

**Dónde se rompe:** si `q` no se asigna en un flanco, conserva su valor: eso es la memoria, no un fallo. Antes
del primer reset vale `UUUU` en las ondas: por eso se resetea.

**Lo usas en:** <!--usos:flip-flop-d-->[M01](../M01-introduccion-diseno-digital/README.md) · [00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md) · [00-his](../M02-introduccion-vhdl/00-historia-y-conceptos.md) · [M04](../M04-diseno-secuencial/README.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [01-lab](../M04-diseno-secuencial/01-lab-registro.md) · [02-lab](../M04-diseno-secuencial/02-lab-contador.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md) · [M05](../M05-maquinas-de-estados/README.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [registro](#registro) · [latch](03-combinacional.md#latch)

<a id="registro"></a>
### Registro

**Qué es:** N flip-flops con el mismo reloj, uno por bit. Una señal `std_logic_vector(3 downto 0)` asignada
dentro de `rising_edge` son 4 flip-flops.

**En el curso:** `registro4` (M04-01): 4 bits con reset síncrono y enable, `registro4: 7 casos OK`. En las
máquinas de estados, el registro de estado; en M07, el sufijo `_r` para lo que sale de un flip-flop.

**Dónde se rompe:** asignaciones fuera del `if rising_edge(clk)`. Con la carga (`if en = '1' then q <= d;`)
fuera del flanco, el testbench falla en `caso 2` a los 21 ns (carga también en el flanco de bajada) y la
síntesis da un `$aldffe` (carga asíncrona) con `Warning: Async reset value '\d' is not constant!` (M04-01).

**Lo usas en:** <!--usos:registro-->[M04](../M04-diseno-secuencial/README.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [01-lab](../M04-diseno-secuencial/01-lab-registro.md) · [02-lab](../M04-diseno-secuencial/02-lab-contador.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md) · [M05](../M05-maquinas-de-estados/README.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [enable](#enable) · [reset síncrono](#reset-sincrono)

<a id="registro-de-desplazamiento"></a>
### Registro de desplazamiento

**Qué es:** un registro que recibe un bit por flanco y corre los demás una posición, en lugar de cargar
todos a la vez.

**En el curso:** `desplazamiento4` en «Constrúyelo tú» de M04-01; el esqueleto vacío falla con
`flanco 1: rst=1 din=1: se esperaba q=0000, pero el circuito da q=UUUU`.

**Dónde se rompe:** como cualquier registro: asignar fuera del flanco o no resetearlo.

**Lo usas en:** <!--usos:registro-de-desplazamiento-->[M04](../M04-diseno-secuencial/README.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [01-lab](../M04-diseno-secuencial/01-lab-registro.md)<!--/usos-->

Relacionado: [registro](#registro)

<a id="reset-sincrono"></a>
### Reset síncrono (y asíncrono)

**Qué es:** la entrada que lleva un registro a un valor conocido (normalmente 0). **Síncrono**: actúa en el
flanco de reloj; **asíncrono**: en cuanto `rst` vale 1.

**En el curso:** el del curso es síncrono, primera rama del `if` dentro de `rising_edge`:
`if rst = '1' then q <= (others => '0'); elsif en = '1' then q <= d;`. Por eso el reset no depende del
enable: con `en = '0'` el caso 6 sigue pasando (M04-01). Comparación en [la tabla](#comparacion-reset).

**Dónde se rompe:** un reset asíncrono «sin decirlo» cambia la especificación: el testbench, que exige que
nada cambie entre flancos, falla en `caso 1` a los 11 ns. Un divisor sin reset hace el primer ms más corto
(M04-03).

**Lo usas en:** <!--usos:reset-sincrono-->[M04](../M04-diseno-secuencial/README.md) · [01-lab](../M04-diseno-secuencial/01-lab-registro.md) · [02-lab](../M04-diseno-secuencial/02-lab-contador.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [enable](#enable) · [¿reset síncrono o asíncrono?](README.md#preguntas-frecuentes)

<a id="enable"></a>
### Enable (habilitación)

**Qué es:** la entrada que decide si en este flanco el registro carga (o cuenta) o se mantiene. No es un
reloj: es una condición que se mira **en** el flanco.

**En el curso:** `en` del registro y del contador (M04-01, M04-02); `tick_ms` y `tick_us` en M04-03; la
habilitación `e` del avisador (M07-02).

**Dónde se rompe:** si la cuenta no está condicionada por `en`, el contador no se para con `en = 0` (M04-02).

**Lo usas en:** <!--usos:enable-->[M04](../M04-diseno-secuencial/README.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [01-lab](../M04-diseno-secuencial/01-lab-registro.md) · [02-lab](../M04-diseno-secuencial/02-lab-contador.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [tick](#tick) · [reloj derivado](#reloj-derivado)

<a id="diseno-sincrono"></a>
### Diseño síncrono

**Qué es:** la regla que hace predecible un circuito secuencial: **un solo reloj**, todos los flip-flops
cambian a la vez en el flanco de subida, y nadie reacciona al cambio de otra señal. Entre flancos, la lógica
combinacional calcula lo que se guardará en el siguiente.

**En el curso:** registro, contador, intermitente, servo, cerradura y semáforo: todos con `rising_edge(clk)`
y nada más.

**Dónde se rompe:** un segundo reloj (`rising_edge(tick)`) o un reloj hecho con lógica: ver
[reloj derivado](#reloj-derivado).

**Lo usas en:** <!--usos:diseno-sincrono-->[M04](../M04-diseno-secuencial/README.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md)<!--/usos-->

Relacionado: [análisis de tiempos](#analisis-de-tiempos)

<a id="analisis-de-tiempos"></a>
### Análisis de tiempos (timing)

**Qué es:** la comprobación que hace la herramienta de síntesis de una FPGA real: que el periodo del reloj
es lo bastante largo para que la lógica entre dos flip-flops termine de calcular.

**En el curso:** no se hace (no hay FPGA ni retardos reales en GHDL); se menciona para entender por qué el
periodo importa y por qué un reloj derivado es peligroso en hardware.

**Dónde se rompe:** un diseño que pasa todos los testbenches puede no cumplir tiempos en el chip: la
simulación comprueba la lógica, no los retardos.

**Lo usas en:** <!--usos:analisis-de-tiempos-->[00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md)<!--/usos-->

Relacionado: [simular no es emular](01-diseno-digital.md#simular-no-es-emular)

<a id="contador"></a>
### Contador

**Qué es:** un registro que, en cada flanco con enable, carga su propio valor más uno.

**En el curso:** `contador4` (M04-02), binario de 4 bits con reset y enable; en «Constrúyelo tú», un
contador de décadas (0 a 9) con una salida `fin` para encadenarlo. Dentro del semáforo (M05) y del
avisador (M07-02), contadores que cuentan ciclos en un estado.

**Dónde se rompe:** sin `numeric_std`, `no declaration for "unsigned"`; con `integer` sin `range`,
`NUMERIC_STD.TO_UNSIGNED: vector truncated` y 32 flip-flops; comparar con `T` en vez de `T - 1` (la cuenta
empieza en 0) dura un ciclo de más.

**Lo usas en:** <!--usos:contador-->[00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md) · [02-lab](../M03-diseno-combinacional/02-lab-decodificador-7-segmentos.md) · [03-lab](../M03-diseno-combinacional/03-lab-comparador-con-proceso.md) · [M04](../M04-diseno-secuencial/README.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [01-lab](../M04-diseno-secuencial/01-lab-registro.md) · [02-lab](../M04-diseno-secuencial/02-lab-contador.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md) · [M05](../M05-maquinas-de-estados/README.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md) · [01-lab](../M06-simulacion-y-validacion/01-lab-casos-dirigidos-y-exhaustivos.md) · [02-lab](../M06-simulacion-y-validacion/02-lab-medir-tiempos.md) · [03-lab](../M06-simulacion-y-validacion/03-lab-testbench-de-un-diseno-ajeno.md) · [01-lab](../M07-buenas-practicas/01-lab-modularidad-y-reutilizacion.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [desbordamiento](#desbordamiento) · [entero con rango](02-lenguaje-vhdl.md#entero-con-rango)

<a id="desbordamiento"></a>
### Desbordamiento

**Qué es:** lo que pasa cuando una cuenta supera el máximo que cabe en sus bits: con `unsigned` vuelve a 0
sola; con un entero con `range`, la simulación se para.

**En el curso:** `contador4` comprueba `15 + 1 = 0` (M04-02).

**Cómo funciona por dentro:** en 4 bits, `1111 + 1 = 1 0000`; el quinto bit no existe y queda `0000`. Con
`natural range 0 to 15`, el 16 no es un valor válido: `bound check failure` si no se escribe
`if cuenta = 15 then cuenta <= 0; else cuenta <= cuenta + 1; end if;`.

**Dónde se rompe:** con un `integer` sin `range`, el 16 cabe (es `10000`) y al convertir a 4 bits sale `0000`:
`q` parece correcto **por casualidad**.

**Lo usas en:** <!--usos:desbordamiento-->[M04](../M04-diseno-secuencial/README.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [02-lab](../M04-diseno-secuencial/02-lab-contador.md) · [00-sim](../M06-simulacion-y-validacion/00-simulacion-y-testbench.md) · [01-lab](../M06-simulacion-y-validacion/01-lab-casos-dirigidos-y-exhaustivos.md)<!--/usos-->

Relacionado: [ancho y resize](03-combinacional.md#ancho-y-resize)

<a id="prescaler"></a>
### Prescaler (divisor)

**Qué es:** un contador que cuenta ciclos de reloj y da un [tick](#tick) de un ciclo cada N. Parte un tiempo
largo en dos contadores pequeños.

**En el curso:** el proceso `divisor` de `intermitente.vhd` (M04-03): cuenta `div` de 0 a `CICLOS_MS - 1` y
pone `tick_ms <= '1'` al dar la vuelta; el proceso `contador_ms` cuenta ticks y conmuta el LED.

**Cómo funciona por dentro:** a 50 MHz (20 ns), 1 ms son 50 000 ciclos y 500 ms, 25 000 000. En el testbench,
con `CICLOS_MS = 10` un «ms» dura 10 × 20 ns = 200 ns, y con `MEDIO_PERIODO_MS = 5` el LED está 50 ciclos
encendido (1000 ns) y otros 50 apagado: periodo de 2000 ns. El VHDL no cambia; solo los números.

**Dónde se rompe:** sin `if rst = '1' then div <= 0;`, el primer ms tras un reset es más corto (920 ns al
arrancar, 820 ns tras un reset).

**Lo usas en:** <!--usos:prescaler-->[M04](../M04-diseno-secuencial/README.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md)<!--/usos-->

Relacionado: [generic](#generic) · [tick](#tick)

<a id="tick"></a>
### Tick

**Qué es:** una señal que vale 1 durante **un** ciclo de cada N: una aguja. Es un **enable**, no un reloj.

**En el curso:** `tick_ms` del intermitente y `tick_us` del servo (M04-03); `base_tiempos` de M07-02 lo
documenta en su cabecera: «tick es un ENABLE, no un reloj».

**Dónde se rompe:** usarlo como reloj (ver [reloj derivado](#reloj-derivado)); olvidar `tick_ms <= '0';`
al principio del proceso y que se quede a 1 siempre.

**Lo usas en:** <!--usos:tick-->[M04](../M04-diseno-secuencial/README.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [02-lab](../M04-diseno-secuencial/02-lab-contador.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [enable](#enable) · [comparación tick/reloj](#comparacion-temporizacion)

<a id="reloj-derivado"></a>
### Reloj derivado

**Qué es:** una señal generada por la lógica que se usa como reloj (`rising_edge(tick)`). Llega más tarde que
el reloj de verdad, por otro camino del chip: dos relojes.

**En el curso:** el «Romper» de M04-03: con `rising_edge(tick_ms)`, el primer encendido llega a los 980 ns al
arrancar y a los 1980 ns tras un reset: el reset no actúa. En la lista de comprobación de M07 es un punto de revisión.

**Dónde se rompe:** en simulación «casi» funciona; en hardware da fallos de tiempos que no se ven al simular.

**Lo usas en:** <!--usos:reloj-derivado-->[M04](../M04-diseno-secuencial/README.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [diseño síncrono](#diseno-sincrono) · [¿por qué no rising_edge(tick)?](README.md#preguntas-frecuentes)

<a id="generic"></a>
### Generic

**Qué es:** un parámetro de la entity que decide **quien la instancia**: un tamaño, un tiempo, un umbral.
Convierte un diseño en una familia.

**En el curso:** `CICLOS_MS` y `MEDIO_PERIODO_MS` del intermitente y `CICLOS_US` del servo (M04-03), con
valores pequeños en el testbench (`generic map (CICLOS_MS => 10, …)`) y en la placa
(`genericos: { CICLOS_US: 1 }`); `N` del `sumador_n` con `for … generate` (M07-01); `CICLOS` de `base_tiempos`
y `CUENTA_MAX` del avisador (M07-02).

**Dónde se rompe:** dejar los valores por defecto en el testbench (25 000 000 de ciclos: la simulación tarda
muchísimo); cambiar el reloj sin cambiar el generic (el LED va al doble). Un valor que no cabe:
`assertion failure … no cabe en 5 bits`.

**Lo usas en:** <!--usos:generic-->[M04](../M04-diseno-secuencial/README.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [01-lab](../M04-diseno-secuencial/01-lab-registro.md) · [02-lab](../M04-diseno-secuencial/02-lab-contador.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md) · [M05](../M05-maquinas-de-estados/README.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md) · [02-lab](../M06-simulacion-y-validacion/02-lab-medir-tiempos.md) · [M07](../M07-buenas-practicas/README.md) · [00-bue](../M07-buenas-practicas/00-buenas-practicas.md) · [01-lab](../M07-buenas-practicas/01-lab-modularidad-y-reutilizacion.md) · [02-lab](../M07-buenas-practicas/02-lab-revisar-y-mejorar.md)<!--/usos-->

Relacionado: [número mágico](07-buenas-practicas.md#numero-magico) · [prescaler](#prescaler)

<a id="pwm"></a>
### PWM (modulación por ancho de pulso)

**Qué es:** una señal que repite un pulso con un periodo fijo y un ancho variable. Un servo de modelismo lee
la posición en el ancho de un pulso que se repite cada 20 ms.

**En el curso:** `servo.vhd` (M04-03 «Constrúyelo tú», y el diseño terminado de M06-02): un contador de µs de
0 a 19 999 y un comparador que pone `pwm` a 1 mientras la cuenta es menor que el ancho.

**Cómo funciona por dentro:** ancho = 1000 µs + 125 µs × `pos`, saturado en 8: `pos 0` → 1000 µs, `pos 1` →
1125, `pos 4` → 1500, `pos 7` → 1875, `pos 8` → 2000 y `pos 15` → 2000. Con `CICLOS_US = 1` y reloj de 10 ns,
un «µs» del diseño son 10 ns de simulación.

**Dónde se rompe:** la base mal: `pos 0: se esperaba ancho 1000 us … pero se mide ancho 2000 us` y +1000 en
todas las posiciones (M06-02).

**Lo usas en:** <!--usos:pwm-->[03-lab](../M03-diseno-combinacional/03-lab-comparador-con-proceso.md) · [M04](../M04-diseno-secuencial/README.md) · [00-rel](../M04-diseno-secuencial/00-reloj-y-flip-flops.md) · [03-lab](../M04-diseno-secuencial/03-lab-temporizacion.md) · [M06](../M06-simulacion-y-validacion/README.md) · [02-lab](../M06-simulacion-y-validacion/02-lab-medir-tiempos.md)<!--/usos-->

Relacionado: [medir con now](06-simulacion.md#medir-con-now) · [patrón de fallo](06-simulacion.md#patron-de-fallo)
