-- Constrúyelo tú: restador completo (resta dos bits y el préstamo que llega).
--   a - b - bin = d, con préstamo de salida bout
-- La entity ya está escrita. Tú declaras los cables internos y escribes las asignaciones.
--
-- Para simularlo (desde esta carpeta):
--   mkdir -p build
--   ghdl -a --std=08 --workdir=build restador_completo.vhd restador_completo_tb.vhd
--   ghdl -e --std=08 --workdir=build restador_completo_tb
--   ghdl -r --std=08 --workdir=build restador_completo_tb --assert-level=error --wave=build/wave.ghw
library ieee;
use ieee.std_logic_1164.all;

entity restador_completo is
  port (
    a, b : in  std_logic;       -- minuendo y sustraendo
    bin  : in  std_logic;       -- préstamo que pide la columna anterior
    d    : out std_logic;       -- diferencia
    bout : out std_logic        -- préstamo que se pide a la columna siguiente
  );
end entity restador_completo;

architecture rtl of restador_completo is
  -- --- PASO 2: los cables internos ------------------------------------
  -- (pega aquí el bloque del paso 2)
begin

  -- --- PASO 3: la diferencia d -----------------------------------------
  -- (pega aquí el bloque del paso 3)

  -- --- PASO 4: el préstamo bout ----------------------------------------
  -- (pega aquí el bloque del paso 4)

end architecture rtl;
