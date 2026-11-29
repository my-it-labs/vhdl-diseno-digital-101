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
  -- (pega aquí el bloque del paso 2)

  -- --- PASO 3: forma simplificada (Karnaugh) ---------------------------
  -- (pega aquí el bloque del paso 3)

end architecture rtl;
