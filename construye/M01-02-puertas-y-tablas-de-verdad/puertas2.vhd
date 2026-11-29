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
  -- (pega aquí el bloque del paso 2)

  -- --- PASO 3: NOR ----------------------------------------------------
  -- (pega aquí el bloque del paso 3)

  -- --- PASO 4: XOR ----------------------------------------------------
  -- (pega aquí el bloque del paso 4)

  -- --- PASO 5: XNOR ---------------------------------------------------
  -- (pega aquí el bloque del paso 5)

end architecture rtl;
