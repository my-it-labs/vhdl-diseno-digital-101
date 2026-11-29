# VHDL Básico / Medio: Fundamentos del Diseño Digital y Descripción Hardware

[Siguiente página →](labs/M01-introduccion-diseno-digital/00-sistemas-digitales.md)

## Objetivo general

Al finalizar el curso, el alumno describe en VHDL circuitos combinacionales, secuenciales y máquinas de
estados sencillos, los valida por simulación con un testbench autocomprobado y es capaz de leer, revisar y
mantener un diseño VHDL ajeno.

## Enfoque

VHDL **describe hardware, no un programa**, y este curso lo trata así: cada concepto se ve como un circuito.
Se empieza por el diseño digital (puertas, tablas de verdad, simplificación), se pasa al lenguaje (entity,
architecture, señales, tipos) y se sube por bloques: combinacional, secuencial con un único reloj, máquinas
de estados, simulación y buenas prácticas.

Todo se hace **solo con simulación**, sin FPGA ni hardware. Cada laboratorio es un ejercicio pequeño e
independiente que se cierra siempre igual:

1. Se lee el **testbench**, que es la especificación: dice qué tiene que hacer el circuito y comprueba
   cada caso con `assert`, con mensajes de lo esperado y lo obtenido.
2. Se simula con **GHDL** con los comandos completos a la vista (analizar, elaborar, ejecutar), sin
   envoltorios que oculten qué pasa.
3. Se miran las **ondas** en Surfer y, en los bloques combinacionales, el **esquema** del circuito que
   sale del código (síntesis con Yosys).
4. Se **rompe** con los errores que de verdad se cometen al aprender (una unidad obsoleta, un `assert`
   que no para la simulación, un latch, un reloj que nunca oscila) y se lee qué dice la herramienta.
5. Se juega con el diseño en una **placa virtual** en el navegador: interruptores, teclado, LEDs,
   display de 7 segmentos, un servo y un osciloscopio en vivo. La placa enseña; el testbench garantiza.
6. En **Constrúyelo tú**, el alumno escribe una pieza hermana en VHDL, bloque a bloque, hasta que su
   testbench pasa.

## Dirigido a

Ingenieros electrónicos y de telecomunicación, técnicos de sistemas digitales, desarrolladores hardware y
profesionales que necesitan interpretar o mantener diseños VHDL: entender qué circuito describe un código,
validarlo con un testbench antes de llevarlo a una FPGA y revisarlo con criterio.

## Conocimientos previos

Se dan por sabidas la informática básica, las matemáticas técnicas (binario, potencias de dos) y las
nociones de electrónica digital básica. No hace falta experiencia previa en VHDL ni en desarrollo hardware:
el lenguaje, el simulador y el visor de ondas se estudian en el curso.

El entorno es un GitHub Codespace que trae todo instalado (GHDL, Yosys, Surfer y la placa virtual): basta
una cuenta de GitHub y un navegador.

## Objetivos específicos

- Distinguir circuitos combinacionales y secuenciales, escribir tablas de verdad y simplificar funciones,
  y demostrar con un testbench exhaustivo que la forma simplificada equivale a la original.
- Leer y escribir una entity y su architecture, usar señales internas y elegir el tipo de dato adecuado.
- Describir multiplexores, decodificadores y comparadores con asignaciones concurrentes y procesos
  combinacionales sin crear latches.
- Describir flip-flops, registros y contadores síncronos y fabricar tiempos contando ciclos de un único reloj.
- Pasar de un problema de control a un diagrama de estados y a una FSM de Moore en VHDL.
- Escribir testbenches con casos dirigidos y exhaustivos, medir tiempos e interpretar los fallos.
- Organizar un diseño en componentes reutilizables y documentados, y revisar y mejorar un diseño existente
  sin romper su testbench.

## Temario

<!-- gen:temario -->
- **[M01 — Introducción al diseño digital](labs/M01-introduccion-diseno-digital/README.md)**
  - [Sistemas digitales](labs/M01-introduccion-diseno-digital/00-sistemas-digitales.md)
  - [Álgebra de Boole](labs/M01-introduccion-diseno-digital/00-sistemas-digitales.md)
  - [Puertas lógicas](labs/M01-introduccion-diseno-digital/02-lab-puertas-y-tablas-de-verdad.md)
  - [Circuitos combinacionales](labs/M01-introduccion-diseno-digital/00-sistemas-digitales.md)
  - [Circuitos secuenciales](labs/M01-introduccion-diseno-digital/00-sistemas-digitales.md)
  - [Operadores lógicos](labs/M01-introduccion-diseno-digital/02-lab-puertas-y-tablas-de-verdad.md)
  - [Tablas de verdad](labs/M01-introduccion-diseno-digital/02-lab-puertas-y-tablas-de-verdad.md)
  - [Simplificación de funciones](labs/M01-introduccion-diseno-digital/03-lab-simplificar-funciones.md)
  - [Comportamiento de circuitos digitales](labs/M01-introduccion-diseno-digital/01-lab-simular-sin-placa.md)
- **[M02 — Introducción a VHDL](labs/M02-introduccion-vhdl/README.md)**
  - [Historia y objetivos del lenguaje](labs/M02-introduccion-vhdl/00-historia-y-conceptos.md)
  - [Conceptos fundamentales](labs/M02-introduccion-vhdl/00-historia-y-conceptos.md)
  - [Entity](labs/M02-introduccion-vhdl/01-lab-entity-y-architecture.md)
  - [Architecture](labs/M02-introduccion-vhdl/01-lab-entity-y-architecture.md)
  - [Señales y tipos de datos](labs/M02-introduccion-vhdl/02-lab-senales-internas.md)
  - [Señales y tipos de datos](labs/M02-introduccion-vhdl/03-tipos-de-datos.md)
- **[M03 — Diseño combinacional](labs/M03-diseno-combinacional/README.md)**
  - [Operadores lógicos](labs/M03-diseno-combinacional/00-describir-combinacional.md)
  - [Asignaciones concurrentes](labs/M03-diseno-combinacional/01-lab-multiplexor.md)
  - [Procesos](labs/M03-diseno-combinacional/03-lab-comparador-con-proceso.md)
  - [Multiplexores](labs/M03-diseno-combinacional/01-lab-multiplexor.md)
  - [Comparadores](labs/M03-diseno-combinacional/03-lab-comparador-con-proceso.md)
  - [Decodificadores](labs/M03-diseno-combinacional/02-lab-decodificador-7-segmentos.md)
- **[M04 — Diseño secuencial](labs/M04-diseno-secuencial/README.md)**
  - [Señales de reloj](labs/M04-diseno-secuencial/00-reloj-y-flip-flops.md)
  - [Flip-flops](labs/M04-diseno-secuencial/01-lab-registro.md)
  - [Registros](labs/M04-diseno-secuencial/01-lab-registro.md)
  - [Contadores](labs/M04-diseno-secuencial/02-lab-contador.md)
  - [Temporización básica](labs/M04-diseno-secuencial/03-lab-temporizacion.md)
- **[M05 — Máquinas de estados](labs/M05-maquinas-de-estados/README.md)**
  - [Concepto de FSM](labs/M05-maquinas-de-estados/00-maquinas-de-estados.md)
  - [Estados y transiciones](labs/M05-maquinas-de-estados/01-lab-cerradura.md)
  - [Diagramas de estados](labs/M05-maquinas-de-estados/00-maquinas-de-estados.md)
  - [Modelado de comportamiento](labs/M05-maquinas-de-estados/01-lab-cerradura.md)
- **[M06 — Simulación y validación](labs/M06-simulacion-y-validacion/README.md)**
  - [Introducción a la simulación](labs/M06-simulacion-y-validacion/00-simulacion-y-testbench.md)
  - [Testbench](labs/M06-simulacion-y-validacion/03-lab-testbench-de-un-diseno-ajeno.md)
  - [Casos de prueba](labs/M06-simulacion-y-validacion/01-lab-casos-dirigidos-y-exhaustivos.md)
  - [Interpretación de resultados](labs/M06-simulacion-y-validacion/02-lab-medir-tiempos.md)
  - [Detección de errores](labs/M06-simulacion-y-validacion/03-lab-testbench-de-un-diseno-ajeno.md)
- **[M07 — Buenas prácticas de diseño](labs/M07-buenas-practicas/README.md)**
  - [Organización del código](labs/M07-buenas-practicas/00-buenas-practicas.md)
  - [Modularidad](labs/M07-buenas-practicas/01-lab-modularidad-y-reutilizacion.md)
  - [Reutilización de componentes](labs/M07-buenas-practicas/01-lab-modularidad-y-reutilizacion.md)
  - [Documentación](labs/M07-buenas-practicas/02-lab-revisar-y-mejorar.md)
  - [Estrategias de mantenimiento](labs/M07-buenas-practicas/00-buenas-practicas.md)
  - [Detectar problemas](labs/M07-buenas-practicas/02-lab-revisar-y-mejorar.md)
  - [Mejorar legibilidad](labs/M07-buenas-practicas/02-lab-revisar-y-mejorar.md)
  - [Aplicar modularidad](labs/M07-buenas-practicas/02-lab-revisar-y-mejorar.md)
  - [Incorporar buenas prácticas](labs/M07-buenas-practicas/02-lab-revisar-y-mejorar.md)
<!-- /gen:temario -->

## Antes de empezar

| Qué | Dónde |
|-----|-------|
| Abrir el entorno | En GitHub, **Code** → **Codespaces** → **Create codespace on main**. La primera vez instala las herramientas; la terminal termina con `Entorno listo`. Si VS Code pregunta si confías en los autores de la carpeta, elige **Confiar en la carpeta y continuar** (sin eso, Surfer y VHDL LS no se activan) |
| Comprobar las herramientas | [M01-01 — Simular un circuito sin placa](labs/M01-introduccion-diseno-digital/01-lab-simular-sin-placa.md) |
| Comandos del curso | [Fichas de comandos](labs/comandos-lab.md) |
| Ver las ondas | [Surfer](labs/surfer.md) |
| La placa virtual | [Placa virtual](labs/placa-virtual.md) |
| Conceptos | [Glosario](labs/glosario/README.md) |

El aviso de confianza que sale al abrir el Codespace por primera vez:

![Aviso «¿Confía en los autores de los archivos de esta carpeta?» con el botón Confiar en la carpeta y continuar](labs/img/entorno-confiar-carpeta.png)

### Cómo está organizado el repositorio

| Carpeta | Qué hay |
|---------|---------|
| `labs/` | Las páginas del curso, un módulo por carpeta |
| `ejercicios/Mxx-NN-…/` | El ejercicio de cada laboratorio: diseño, testbench y `placa.yaml` |
| `construye/Mxx-NN-…/` | Las piezas de «Constrúyelo tú»: esqueleto, testbench y `solucion/` |
| `scripts/` | Atajos: simular, esquema, placa virtual, probar todo |
| `tools/placa/` | La placa virtual (no hace falta tocarla) |

### Guardar tu trabajo

Lo que escribes en `construye/` y los cambios en `ejercicios/` son tuyos: guárdalos en **tu fork**.

1. En la página del repositorio, pulsa **Fork** y crea el tuyo.
2. Abre el Codespace **desde tu fork**: así `origin` es tu fork.

```bash
# Un commit por laboratorio, en tu fork (origin)
git add -A
git commit -m "M03-02: hex7 con ROM"
git push
```

Para recibir correcciones del curso, añade el repositorio original como `upstream`:

```bash
# Una sola vez: el repositorio del curso como upstream
git remote add upstream https://github.com/my-it-labs/vhdl-diseno-digital-101.git
# Cada vez que quieras traer correcciones
git fetch upstream
git merge upstream/main
```

Lo que generan las simulaciones (`build/`, ondas `.ghw`) queda fuera de Git (`.gitignore`).

## Empieza aquí

<!-- gen:empieza -->
→ **[M01 — Sistemas digitales y álgebra de Boole](labs/M01-introduccion-diseno-digital/00-sistemas-digitales.md)**
<!-- /gen:empieza -->
