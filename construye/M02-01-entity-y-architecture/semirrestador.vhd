-- Constrúyelo tú: semirrestador (resta dos bits).
--   a - b = d, con préstamo bout ("pido una prestada" cuando a < b)
-- La entity ya está escrita: son las patillas que el testbench espera.
-- Tú escribes la architecture, paso a paso, en los huecos de abajo.
--
-- Para simularlo (desde esta carpeta):
--   mkdir -p build
--   ghdl -a --std=08 --workdir=build semirrestador.vhd semirrestador_tb.vhd
--   ghdl -e --std=08 --workdir=build semirrestador_tb
--   ghdl -r --std=08 --workdir=build semirrestador_tb --assert-level=error --wave=build/wave.ghw
library ieee;
use ieee.std_logic_1164.all;

entity semirrestador is
  port (
    a, b : in  std_logic;       -- minuendo y sustraendo
    d    : out std_logic;       -- diferencia
    bout : out std_logic        -- préstamo (borrow out)
  );
end entity semirrestador;

architecture rtl of semirrestador is
begin

  -- --- PASO 2: la diferencia d -----------------------------------------
  -- (pega aquí el bloque del paso 2)

  -- --- PASO 3: el préstamo bout ----------------------------------------
  -- (pega aquí el bloque del paso 3)

end architecture rtl;
