# Glosario 5 — Máquinas de estados

[← Hoja anterior](04-secuencial.md) · [Índice del glosario](README.md) · [Siguiente hoja →](06-simulacion.md)

Cómo se describe un problema de control: la máquina de estados finitos, sus tres bloques (registro de
estado, lógica de siguiente estado y salida), Moore frente a Mealy, el diagrama y la tabla de
transiciones, el tipo enumerado, el modelo de dos procesos, la codificación de estados y los pulsos de un
ciclo. Se presentan en M05.

---

<a id="mapa"></a>
## 1. El mapa de familias

✔ = lo usas en el curso · ○ = hermano que no usamos · ✘ = anti-patrón que se ve en un lab.

```text
Cómo se calcula la salida
├── ✔ Moore: solo del estado ........................ cerradura, detector, semáforo (M05)
└── ○ Mealy: del estado y de las entradas (solo como comparación)

Cómo se escribe en VHDL
├── ✔ Dos procesos: registro (con reloj) + siguiente (process(all)) + salida concurrente · M05
└── ○ Un proceso: el case dentro del rising_edge

Codificación de los estados
├── ✔ Binaria: la que elige ghdl --synth para un tipo enumerado · M05-01 (2 flip-flops)
├── ○ One-hot: un flip-flop por estado (lo típico en síntesis para FPGA)
└── ○ Gray: entre estados seguidos cambia un solo bit

Qué hace avanzar la máquina
├── ✔ Un evento de un ciclo (pulso) ................. cerradura: tecla_valida
├── ✔ El tiempo, con un contador dentro del estado .. semáforo
└── ✘ Un evento que dura varios ciclos: la FSM lo cuenta varias veces · M05-01
```

<a id="comparacion-moore-mealy"></a>
### Comparación: Moore o Mealy

| | ✔ Moore | ○ Mealy |
|--|--|--|
| **Cómo funciona** | La salida solo mira el estado; cambia en el flanco | La salida mira el estado y las entradas; cambia en cuanto cambia una entrada |
| **Cuándo se elige** | Por defecto: salida limpia, fácil de leer, sin caminos de la entrada a la salida | Cuando hace falta responder en el mismo ciclo, con menos estados |
| **Qué cuesta** | Un ciclo de retraso; a veces un estado más | Un pico en una entrada pasa a la salida |
| **En el curso** | `abierta <= '1' when estado = ABIERTO else '0';` sube en el flanco de 55 ns; `pulso` en el de 15 ns | `pulso <= '1' when estado = SUELTO and boton = '1' else '0';` (solo de ejemplo) |

<a id="comparacion-procesos"></a>
### Comparación: dos procesos o uno

| | ✔ Dos procesos | ○ Un proceso |
|--|--|--|
| **Cómo funciona** | `registro` copia `estado_sig` en cada flanco; `siguiente` calcula `estado_sig` | El `case` va dentro del `rising_edge` y asigna `estado` directamente |
| **Cuándo se elige** | Cuando se quiere ver cada bloque del dibujo en el código y `estado_sig` en las ondas | Máquinas cortas |
| **Qué cuesta** | El valor por defecto `estado_sig <= estado;` es obligatorio | Una salida escrita dentro sale un ciclo más tarde; sin `estado_sig` que mirar |
| **En el curso** | `cerradura.vhd`, `detector.vhd`, `semaforo.vhd` | — |

---

## 2. Los conceptos

<a id="maquina-de-estados"></a>
### Máquina de estados (FSM)

**Qué es:** un circuito secuencial que en cada momento está en **uno** de un número finito de estados. Se
compone de un registro que guarda lo que el circuito recuerda y de una lógica que decide a dónde ir en el
próximo flanco y qué sale hacia fuera.

**En el curso:** la cerradura 1-2-3 (`cerradura.vhd`, M05-01), el detector de pulsación (M05-00) y el
semáforo de «Constrúyelo tú». También son FSM un protocolo serie, una expendedora o un ascensor.

**Dónde se rompe:** casi siempre por el valor por defecto que falta (latch) o por un evento que dura más de
un ciclo.

**Lo usas en:** <!--usos:maquina-de-estados-->[00-sis](../M01-introduccion-diseno-digital/00-sistemas-digitales.md) · [03-tip](../M02-introduccion-vhdl/03-tipos-de-datos.md) · [M04](../M04-diseno-secuencial/README.md) · [01-lab](../M04-diseno-secuencial/01-lab-registro.md) · [M05](../M05-maquinas-de-estados/README.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md)<!--/usos-->

Relacionado: [registro de estado](#registro-de-estado) · [diagrama de estados](#diagrama-de-estados)

<a id="registro-de-estado"></a>
### Registro de estado

**Qué es:** los flip-flops que guardan el estado actual. Solo cambia en el flanco de reloj: en cada flanco,
`estado <= estado_sig;` (o el estado inicial si hay reset).

**En el curso:** el proceso `registro` de la cerradura, con `estado <= ESPERA;` en el reset. En Yosys es un
único `$sdffe` de 2 bits (flip-flop con reset síncrono y enable).

**Dónde se rompe:** buscar `estado` en el testbench de Surfer: está dentro del diseño, en **Scopes** →
`cerradura_tb` → `dut`.

**Lo usas en:** <!--usos:registro-de-estado-->[M05](../M05-maquinas-de-estados/README.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md)<!--/usos-->

Relacionado: [registro](04-secuencial.md#registro) · [lógica de siguiente estado](#estado-siguiente)

<a id="estado-siguiente"></a>
### Lógica de siguiente estado (`estado_sig`)

**Qué es:** el bloque combinacional que mira el estado y las entradas y decide a qué estado se irá en el
próximo flanco. Es el diagrama, flecha a flecha.

**En el curso:** `siguiente: process (all)` con `estado_sig <= estado;` en la primera línea y un `case` con un
`when` por estado (cerradura y detector).

**Dónde se rompe:** sin `estado_sig <= estado;`, la rama `tecla_valida = 0` no asigna: `1-2-3: se esperaba
abierta=1, pero el circuito da abierta=0` y `latch infered for net "estado_sig"` (M05-01).

**Lo usas en:** <!--usos:estado-siguiente-->[M05](../M05-maquinas-de-estados/README.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md)<!--/usos-->

Relacionado: [valor por defecto](03-combinacional.md#valor-por-defecto) · [modelo de dos procesos](#modelo-de-dos-procesos)

<a id="transicion"></a>
### Transición

**Qué es:** el paso de un estado a otro, que ocurre **en el flanco de reloj** si se cumple una condición de
las entradas. Las flechas «a sí mismo» (quedarse) existen aunque no se dibujen.

**En el curso:** en la cerradura, todas las transiciones ocurren en un flanco con `tecla_valida = 1`:
estando en `UNO`, llega un 2 → `DOS`; llega otra tecla → `ESPERA`. En Surfer, a los 15 ns `estado` pasa a `uno`.

**Dónde se rompe:** olvidar que la FSM mira sus entradas en **cada** flanco: una tecla de 3 ciclos son 3
transiciones.

**Lo usas en:** <!--usos:transicion-->[M05](../M05-maquinas-de-estados/README.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md)<!--/usos-->

Relacionado: [tabla de transiciones](#tabla-de-transiciones) · [pulso de un ciclo](#pulso-de-un-ciclo)

<a id="moore"></a>
### Máquina de Moore

**Qué es:** una FSM cuya salida depende **solo del estado**. Cambia en el flanco, un ciclo después de la
entrada que la provoca, y sale limpia del registro. En el diagrama, la salida va dentro del estado.

**En el curso:** las tres del módulo. `abierta` sube en el flanco de 55 ns, cuando `estado` pasa a `abierto`;
el `pulso` del detector, en el de 15 ns (el `report` lo ve a los 16 ns).

**Dónde se rompe:** esperar la salida en el mismo ciclo de la entrada.

**Lo usas en:** <!--usos:moore-->[M05](../M05-maquinas-de-estados/README.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md)<!--/usos-->

Relacionado: [comparación Moore/Mealy](#comparacion-moore-mealy) · [¿Moore o Mealy?](README.md#preguntas-frecuentes)

<a id="mealy"></a>
### Máquina de Mealy

**Qué es:** una FSM cuya salida depende del estado **y de las entradas**. Responde en el mismo ciclo y suele
necesitar menos estados, pero un pico en una entrada llega a la salida. En el diagrama, la salida va en la
flecha (`entrada / salida`).

**En el curso:** solo como comparación en M05-00:
`pulso <= '1' when estado = SUELTO and boton = '1' else '0';`.

**Dónde se rompe:** fallos espurios cuando la entrada no está sincronizada con el reloj.

**Lo usas en:** <!--usos:mealy-->[M05](../M05-maquinas-de-estados/README.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md)<!--/usos-->

Relacionado: [Moore](#moore)

<a id="diagrama-de-estados"></a>
### Diagrama de estados

**Qué es:** el dibujo de una FSM: un círculo por estado, una flecha por transición con su condición y la flecha
de entrada al estado inicial (el del reset). Se dibuja **antes** de escribir VHDL.

**En el curso:** los diagramas Mermaid de M05: la cerradura (`ESPERA` → `UNO` → `DOS` → `ABIERTO`) y el
detector (`SUELTO` → `FLANCO` → `MANTENIDO`). Cada flecha es una rama del `case`.

**Dónde se rompe:** las flechas «a sí mismo» no dibujadas también hay que escribirlas: eso hace el valor por
defecto.

**Lo usas en:** <!--usos:diagrama-de-estados-->[M05](../M05-maquinas-de-estados/README.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md)<!--/usos-->

Relacionado: [tabla de transiciones](#tabla-de-transiciones)

<a id="tabla-de-transiciones"></a>
### Tabla de transiciones

**Qué es:** el diagrama en forma de tabla: estado actual, condición, estado siguiente y salida. Es casi el
`case` del VHDL.

**En el curso:** la tabla de la cerradura en M05-00, con la última fila «cualquiera, `tecla_valida = 0` → el mismo».

**Dónde se rompe:** una fila que falta es una rama sin asignar.

**Lo usas en:** <!--usos:tabla-de-transiciones-->[M05](../M05-maquinas-de-estados/README.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md)<!--/usos-->

Relacionado: [diagrama de estados](#diagrama-de-estados)

<a id="tipo-enumerado"></a>
### Tipo enumerado

**Qué es:** un tipo que es una lista de nombres: `type tipo_estado is (ESPERA, UNO, DOS, ABIERTO);`. El código
habla de `ESPERA`, no de `"00"`, y las ondas enseñan el nombre.

**En el curso:** `estado_t is (REPOSO, CONTANDO, FIN)` en `tipos_tb.vhd` (M02-03: posición 0, siguiente
`contando`, último `fin`) y los estados de la cerradura, el detector y el semáforo (M05). Surfer los muestra
en minúsculas (`uno`, `abierto`).

**Dónde se rompe:** VHDL no distingue mayúsculas: un estado `ABIERTA` y un puerto `abierta` son el mismo
nombre (`identifier "abierta" already used for a declaration`). Por eso el estado es `ABIERTO`.

**Lo usas en:** <!--usos:tipo-enumerado-->[03-tip](../M02-introduccion-vhdl/03-tipos-de-datos.md) · [M05](../M05-maquinas-de-estados/README.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md)<!--/usos-->

Relacionado: [codificación de estados](#codificacion-de-estados)

<a id="modelo-de-dos-procesos"></a>
### Modelo de dos procesos

**Qué es:** la forma de escribir una FSM en la que cada bloque del dibujo es un trozo de VHDL: un proceso con
reloj (`registro`), uno combinacional (`siguiente`) y la salida como asignación concurrente.

**En el curso:** el que usan la cerradura, el detector y el semáforo. El de un proceso se enseña en M05-00
para compararlo ([tabla](#comparacion-procesos)).

**Dónde se rompe:** en el proceso combinacional, sin valor por defecto, latch.

**Lo usas en:** <!--usos:modelo-de-dos-procesos-->[M05](../M05-maquinas-de-estados/README.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md)<!--/usos-->

Relacionado: [lógica de siguiente estado](#estado-siguiente)

<a id="codificacion-de-estados"></a>
### Codificación de estados

**Qué es:** cómo se numera cada estado en los flip-flops: binaria (menos flip-flops), one-hot (un flip-flop por
estado) o Gray (un solo bit cambia entre estados seguidos). Con un tipo enumerado la decide la síntesis.

**En el curso:** en M05-01, `ghdl --synth` codifica la cerradura en binario, en el orden en que se escribieron
los estados.

**Cómo funciona por dentro:** `grep -B1 "estado ==" build/cerradura.v` enseña `estado == 2'b00` en la línea
40 (`when ESPERA`), `2'b01` en la 41 (`UNO`), `2'b10` en la 42 (`DOS`) y `2'b11` en la 43 (`ABIERTO`) y en la
49 (la salida `abierta`): 4 estados en 2 flip-flops. One-hot serían 4.

**Dónde se rompe:** escribir los estados como números a mano: se pierde el nombre en las ondas y en el código,
y otra herramienta podría elegir otra codificación igual de válida.

**Lo usas en:** <!--usos:codificacion-de-estados-->[M05](../M05-maquinas-de-estados/README.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md)<!--/usos-->

Relacionado: [tipo enumerado](#tipo-enumerado)

<a id="pulso-de-un-ciclo"></a>
### Pulso de un ciclo

**Qué es:** un evento que vale 1 durante exactamente **un** ciclo de reloj. Una FSM evalúa sus entradas en
cada flanco, así que todo lo que cuenta eventos necesita que cada evento dure un ciclo.

**En el curso:** `tecla_valida` de la cerradura (`CICLOS_PULSO = 1` en el testbench; en la placa,
`ns_por_paso: 10`, igual al periodo). Con la tecla 3 ciclos: `ESPERA` → `UNO` → `ESPERA` → `UNO`.

**Dónde se rompe:** en M05-01, con la tecla 2 ciclos, 1-2-3 no abre; en la placa, con `ns_por_paso` mayor
que el periodo, cada pulso dura 20 ns (dos flancos) y tampoco.

**Lo usas en:** <!--usos:pulso-de-un-ciclo-->[M05](../M05-maquinas-de-estados/README.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md) · [01-lab](../M05-maquinas-de-estados/01-lab-cerradura.md)<!--/usos-->

Relacionado: [detector de pulsación](#detector-de-pulsacion) · [tick](04-secuencial.md#tick)

<a id="detector-de-pulsacion"></a>
### Detector de pulsación

**Qué es:** una FSM de Moore pequeña que convierte un botón mantenido (millones de ciclos) en un pulso de un
ciclo: estados `SUELTO`, `FLANCO` (la salida `pulso` vale 1) y `MANTENIDO`.

**En el curso:** `ejercicios/M05-00-detector-pulsacion/`: el testbench mantiene `boton = 1` 4 ciclos y
termina con `detector: 4 ciclos pulsado = 1 pulso OK`.

**Dónde se rompe:** con un botón real también hace falta un antirrebote antes: el rebote serían varias
pulsaciones.

**Lo usas en:** <!--usos:detector-de-pulsacion-->[M05](../M05-maquinas-de-estados/README.md) · [00-maq](../M05-maquinas-de-estados/00-maquinas-de-estados.md)<!--/usos-->

Relacionado: [pulso de un ciclo](#pulso-de-un-ciclo) · [Moore](#moore)
