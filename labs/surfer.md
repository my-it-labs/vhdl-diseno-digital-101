# Ver las ondas con Surfer

Hoja de apoyo: cómo abrir y leer las ondas de una simulación con **Surfer**, el visor que trae el
Codespace como extensión de VS Code (`surfer-project.surfer`). Cada lab te dice qué señales mirar;
aquí está el cómo.

Las ondas son una **grabación** de la simulación: GHDL las escribe en `build/wave.ghw` mientras simula
(opción `--wave=build/wave.ghw` de [`ghdl -r`](comandos-lab.md#ghdl-r)) y Surfer solo las enseña. No es
algo vivo: si cambias el VHDL, vuelve a simular y vuelve a abrir el fichero. Lo vivo es la
[placa virtual](placa-virtual.md).

<a id="abrir"></a>
## 1. Abrir el fichero de ondas

1. Simula con `--wave=build/wave.ghw` (lo hacen todos los labs y [`scripts/sim.sh`](comandos-lab.md#sim-sh)).
2. En el **Explorador** de VS Code, abre la carpeta del ejercicio y después `build/`.
3. Haz clic en `wave.ghw`. Se abre en una pestaña con Surfer.

Si VS Code pregunta con qué abrirlo, elige **Surfer**.

![wave.ghw abierto en Surfer: el Explorador con build/wave.ghw, el panel Scopes con el testbench y la vista de ondas aún vacía](img/surfer-abrir.png)

> [!NOTE]
> La apertura rápida (`Ctrl+P`) **no encuentra** `wave.ghw`: `build/` está en `.gitignore` y VS Code no lo
> busca. Ábrelo desde el **Explorador** o con `code build/wave.ghw`.
>
> Si la ventana dice **Modo restringido** (barra azul arriba o en la barra de estado), VS Code no ha
> activado aún las extensiones del repositorio. Pulsa en el aviso y elige **Confiar en la carpeta y
> continuar**: el repositorio es el del curso.

```bash
# También puedes abrirlo desde la terminal (en la carpeta del ejercicio)
code build/wave.ghw
```

<a id="anadir-senales"></a>
## 2. Añadir señales

Al abrirlo, la vista de ondas está vacía: tú eliges qué señales ver.

1. En el panel **Scopes** (la jerarquía del diseño), haz clic en el testbench, p. ej. `puerta_and_tb`.
   Debajo aparece `dut`, el circuito que se prueba: sus señales son las mismas que las del testbench,
   porque están conectadas por el `port map`.
2. En el panel **Variables**, haz clic en cada señal que quieras ver. Se añade a la vista de ondas.

> [!WARNING]
> Añade **todas las entradas** del circuito, no solo las que crees que importan. Con un sumador, si no
> añades `cin`, verás `2 + 1 = 4` y parecerá un error: es `2 + 1 + 1`. Si ves filas con «Not available»,
> son de una vista anterior con señales que ya no existen: quítalas.

![Surfer con mux4_tb seleccionado en Scopes, sus variables en Variables y las siete señales añadidas a la vista](img/surfer-anadir-senales.png)

> [!NOTE]
> El eje de tiempos sale en **fs** (femtosegundos): `10000000 fs` son 10 ns. Para leerlo en ns:
> **Settings** → **Time unit** → **ns**. Se ajusta en cada fichero que abres.

<a id="formato-bus"></a>
## 3. Ver un bus como número

Un vector (`std_logic_vector`, `unsigned`) se dibuja como una banda con su valor escrito dentro. Por
defecto puede salir en hexadecimal.

1. Haz clic derecho en el nombre de la señal (a la izquierda de la onda).
2. En **Format**, elige **Unsigned** (decimal sin signo), **Signed** (con signo) o **Binary** (bits).

![Menú contextual de una señal en Surfer con el submenú Format: Binary, Hexadecimal, Signed, Unsigned…](img/surfer-format.png)

Un `std_logic_vector` sale en hexadecimal; un `unsigned` o un `signed` ya sale en decimal.

| Para… | Formato |
|-------|---------|
| Leer un número (`a = 6`) | Unsigned |
| Ver qué bit cambia (`110`) | Binary |
| Una resta que da negativo en una ALU | Signed |
| Los segmentos de un display | Binary |

<a id="cursores"></a>
## 4. Medir tiempos con el cursor

1. Haz clic en la zona de ondas, justo en un cambio de la señal (p. ej. el flanco de subida de `pwm`):
   aparece el **cursor**, una línea vertical, y el tiempo en el que está.
2. Junto a cada nombre de señal aparece su **valor en el instante del cursor**.
3. Para medir un ancho, pon el cursor en la subida y apunta el tiempo; después en la bajada. La resta es
   el ancho del pulso.
4. Para acercarte, usa la rueda del ratón con `Ctrl` sobre las ondas; para ver toda la simulación,
   **View** → **Zoom to fit** (ajustar al ancho).

![Ondas del multiplexor en decimal con el cursor en 35 ns: la columna de valores muestra sel = 3 e y = 12](img/M03-01-surfer-cursor.png)

> [!TIP]
> Medir con el cursor sirve para **entender**; para **garantizar** que un tiempo es correcto, lo mide el
> testbench con `now` y lo comprueba con `assert` (M06-02).

<a id="no-se-ve"></a>
## 5. Lo que no verás en Surfer

- Los mensajes de `report` y `assert`: salen en la terminal, no en las ondas.
- El último caso, si el testbench termina justo después del último estímulo: por eso los testbenches
  del curso hacen un `wait for T;` antes de `std.env.finish`.
- Las variables de un proceso: Surfer muestra señales.

## GTKWave

GTKWave es el visor clásico de ondas. Lee los mismos ficheros (`.ghw`, `.vcd`), pero es una aplicación
de escritorio y en el Codespace no hay escritorio. Si lo tienes instalado en tu equipo, abre con él el
`wave.ghw` que te descargues del Codespace.
