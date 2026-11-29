-- Constrúyelo tú: las otras cuatro puertas de dos entradas (NAND, NOR, XOR, XNOR).
-- La entity ya está completa; tú escribes una línea por puerta, un paso cada vez.
-- Para simularlo (dentro de esta carpeta):
--   mkdir -p build
--   ghdl -a --std=08 --workdir=build puertas2.vhd puertas2_tb.vhd
--   ghdl -e --std=08 --workdir=build puertas2_tb
--   ghdl -r --std=08 --workdir=build puertas2_tb --assert-level=error --wave=build/wave.ghw
library ieee;
use ieee.std_logic_1164.all;

entity puertas2 is
  port (
    a, b   : in  std_logic;     -- dos entradas de 1 bit
    y_nand : out std_logic;     -- NOT (a AND b)
    y_nor  : out std_logic;     -- NOT (a OR b)
    y_xor  : out std_logic;     -- 1 si a y b son distintas
    y_xnor : out std_logic      -- 1 si a y b son iguales
  );
end entity puertas2;

architecture rtl of puertas2 is
begin

  -- --- PASO 2: NAND ---------------------------------------------------
  y_nand <= a nand b;          -- 0 solo si las dos valen 1

  -- --- PASO 3: NOR ----------------------------------------------------
  y_nor  <= a nor b;           -- 1 solo si las dos valen 0

  -- --- PASO 4: XOR ----------------------------------------------------
  y_xor  <= a xor b;           -- 1 si son distintas

  -- --- PASO 5: XNOR ---------------------------------------------------
  y_xnor <= a xnor b;          -- 1 si son iguales

end architecture rtl;
