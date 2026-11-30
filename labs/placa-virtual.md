# La placa virtual

Hoja de apoyo: qué es la placa virtual del curso, cómo se arranca y cómo se describe una placa con
`placa.yaml`.

El curso no usa FPGA física. Para **jugar** con tu diseño como si estuviera en una placa, con
interruptores, pulsadores, un teclado, LEDs, un display de 7 segmentos o un servo, el curso trae una
placa virtual: GHDL simula tu VHDL «en vivo» y una página web te deja mover las entradas y ver las
salidas al momento.

```text
navegador (controles) ⇄ HTTP :8080 ⇄ tools/placa/placa.py (cocotb) ⇄ VPI ⇄ GHDL simulando tu VHDL
```

> [!IMPORTANT]
> **La placa enseña; el testbench con `assert` garantiza.** En la placa pruebas los casos que se te
> ocurren; el testbench prueba los que tocan, todos, cada vez. Un diseño está bien cuando su testbench
> pasa, no cuando «en la placa parece que va».

<a id="arrancar"></a>
## 1. Arrancarla

Desde la raíz del repositorio, con la carpeta (tiene que tener `placa.yaml`):

```bash
scripts/placa.sh ejercicios/M01-01-simular-sin-placa
```

Si ya estás dentro de la carpeta del ejercicio o de `construye/`, basta con `placa.sh`: `scripts/` está en
el `PATH` del Codespace.

**Resultado esperado** (última línea; antes salen los mensajes de carga de cocotb):

```text
     0.00ns INFO     cocotb.puerta_and                  Placa virtual de 'puerta_and' en http://localhost:8080  (Ctrl+C para parar)
```

Codespaces reenvía el puerto 8080 y abre la página en otra pestaña del navegador. Si no se abre, ve a la
pestaña **PUERTOS** (PORTS) del panel inferior de VS Code, busca el puerto **8080** («Placa virtual») y pulsa el
icono del globo (**Abrir en el navegador**). Con VS Code en inglés, la pestaña es **PORTS** y el botón
**Open in Browser**.

![Pestaña Puertos con el puerto 8080 «Placa virtual» y el icono del globo, Abrir en el navegador](img/placa-puertos.png)

Para pararla, `Ctrl+C` en la terminal. Solo puede haber una placa abierta a la vez: todas usan el 8080.
La ficha completa del comando está en [comandos-lab.md](comandos-lab.md#placa-sh).

<a id="pagina"></a>
## 2. Qué hay en la página

| Zona | Qué muestra |
|------|-------------|
| **ENTRADAS** | Un interruptor por bit de cada entrada (o un pulsador, o un teclado hexadecimal) y su valor |
| **SALIDAS** | Un LED por bit de cada salida y su valor en `dec`, `bin` o `hex`; o un display de 7 segmentos, o un servo |
| **Osciloscopio** | Las señales a lo largo del **tiempo simulado**, con su ventana (zoom de tiempo) y el botón **Pausa** |
| **Esquema sintetizado (Yosys)** | El circuito que sale de tu VHDL, el mismo que con [`ghdl --synth`](comandos-lab.md#ghdl-synth) |

El tiempo de la placa es **simulado**: cada paso de la placa avanza el reloj de la simulación unos
nanosegundos, y la página se refresca varias veces por segundo.

![Placa del decodificador bcd7 con d = 7: el display muestra un 7, los LEDs de seg y el osciloscopio con d y seg](img/M03-02-placa-7.png)

Al desplegar **Esquema sintetizado (Yosys)** se ve el circuito; aquí, el del contador de M04-02:

![Esquema del contador: un registro $sdffe con clk, en y rst, y un sumador $add que suma 1 a q](img/M04-02-placa-esquema.png)

<a id="placa-yaml"></a>
## 3. Describir una placa: `placa.yaml`

Cada carpeta que se puede ver en la placa trae su `placa.yaml`. No hace falta programar nada: se dice qué
entidad se monta y qué control lleva cada patilla.

```yaml
top: servo                          # entidad que se monta (el DISEÑO, no el testbench)
genericos: { CICLOS_US: 1 }         # opcional: valores de los generics (-gNOMBRE=valor)
reloj: { senal: clk, periodo_ns: 10 }   # opcional: la placa genera el reloj
ns_por_paso: 20000                  # tiempo simulado por paso (por defecto 10)
pasos_por_segundo: 30               # pasos por segundo real (por defecto 30)
ventanas_ns: [400000, 1000000]      # opcional: ventanas del osciloscopio
entradas:
  - { senal: a, ancho: 3 }                    # interruptores de n bits (por defecto, 1 bit)
  - { senal: rst, control: pulsador }         # vale 1 mientras lo mantienes pulsado
  - { senal: key, ancho: 4, control: teclado, pulso: key_valid }   # teclado hexadecimal + pulso de un paso
salidas:
  - { senal: s, ancho: 3 }                    # LEDs y valor
  - { senal: seg, ancho: 7, vista: 7seg, activo_bajo: true }       # display, orden "abcdefg"
  - { senal: pwm, vista: servo, min_ns: 10000, max_ns: 20000, ns_por_us: 10 }
osciloscopio:                       # opcional: qué trazas dibujar (por defecto, todas)
  - a
  - { nombre: "cout&s", concat: [cout, s] }   # traza compuesta: la palabra completa
```

| Clave | Para qué |
|-------|----------|
| `top` | La entidad que se monta. Sus patillas son las que nombras en `entradas` y `salidas` |
| `reloj` | Si el diseño es secuencial, la placa hace de oscilador: genera `clk` con ese periodo |
| `ns_por_paso`, `pasos_por_segundo` | La «velocidad» de la placa: cuánto tiempo simulado avanza por segundo real. Un contador con 1 paso = 1 ciclo y 4 pasos por segundo cuenta a cámara lenta |
| `genericos` | Para escalar tiempos sin tocar el VHDL: un servo de 20 ms a 50 MHz son 1 000 000 de ciclos; con `CICLOS_US: 1` son 20 000 |
| `osciloscopio` | Qué señales dibujar y en qué orden |

<a id="errores"></a>
## 4. Problemas frecuentes

| Síntoma | Causa | Arreglo |
|---------|-------|---------|
| `port is already allocated` o `Address already in use` | Otra placa sigue abierta en el 8080 | `Ctrl+C` en la terminal de la otra placa |
| `(no se pudo generar el esquema)` | El diseño no se puede sintetizar (p. ej. usa `wait for`) | La placa funciona igual; el esquema es opcional |
| La página no cambia al mover un interruptor | La simulación se ha parado (mira la terminal) o has pulsado **Pausa** | Vuelve a arrancar la placa, o pulsa **Seguir** |
| `ModuleNotFoundError` en la terminal | Se está usando un Python que no es el del curso | Ejecuta la placa con `scripts/placa.sh`, que usa `/opt/venv` |
