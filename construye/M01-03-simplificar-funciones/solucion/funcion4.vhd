-- Constrúyelo tú: una función de 4 variables en sus dos formas.
--   f = Σm(0, 2, 5, 7, 8, 10, 13, 15)   (vale 1 en esas filas de la tabla; a es el bit de más peso)
--   f_canonica: la suma de minterms, un término por fila que vale 1   (paso 2)
--   f_simple:   la expresión que sale del mapa de Karnaugh           (paso 3)
-- Para simularlo (dentro de esta carpeta):
--   mkdir -p build
--   ghdl -a --std=08 --workdir=build funcion4.vhd funcion4_tb.vhd
--   ghdl -e --std=08 --workdir=build funcion4_tb
--   ghdl -r --std=08 --workdir=build funcion4_tb --assert-level=error --wave=build/wave.ghw
library ieee;
use ieee.std_logic_1164.all;

entity funcion4 is
  port (
    a, b, c, d : in  std_logic;  -- a es el bit de más peso: abcd = 0101 es la fila 5
    f_canonica : out std_logic;  -- f escrita como suma de minterms
    f_simple   : out std_logic   -- f simplificada
  );
end entity funcion4;

architecture rtl of funcion4 is
begin

  -- --- PASO 2: forma canónica (suma de minterms) -----------------------
  -- Un término AND por cada fila que vale 1 (' = NOT):
--   fila 0 = 0000 -> a'b'c'd'    fila 8  = 1000 -> ab'c'd'
--   fila 2 = 0010 -> a'b'cd'     fila 10 = 1010 -> ab'cd'
--   fila 5 = 0101 -> a'bc'd      fila 13 = 1101 -> abc'd
--   fila 7 = 0111 -> a'bcd       fila 15 = 1111 -> abcd
f_canonica <= (not a and not b and not c and not d)   -- fila 0
           or (not a and not b and     c and not d)   -- fila 2
           or (not a and     b and not c and     d)   -- fila 5
           or (not a and     b and     c and     d)   -- fila 7
           or (    a and not b and not c and not d)   -- fila 8
           or (    a and not b and     c and not d)   -- fila 10
           or (    a and     b and not c and     d)   -- fila 13
           or (    a and     b and     c and     d);  -- fila 15

  -- --- PASO 3: forma simplificada (Karnaugh) ---------------------------
  -- Dos grupos de cuatro unos en el mapa de Karnaugh:
--   las cuatro esquinas (b=0, d=0)      -> b'd'
--   el cuadrado central (b=1, d=1)      -> bd
-- a y c cambian dentro de cada grupo: no aparecen.
f_simple <= (not b and not d) or (b and d);

end architecture rtl;
