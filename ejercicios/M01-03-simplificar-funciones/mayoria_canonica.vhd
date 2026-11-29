-- Función mayoría de 3 entradas, en forma CANÓNICA (suma de minterms):
-- un término AND por cada fila de la tabla de verdad que vale 1.
--   m = a'bc + ab'c + abc' + abc        (' = NOT)
library ieee;
use ieee.std_logic_1164.all;

entity mayoria_canonica is
  port (
    a, b, c : in  std_logic;
    m       : out std_logic     -- 1 si al menos dos entradas valen 1
  );
end entity mayoria_canonica;

architecture rtl of mayoria_canonica is
begin
  m <= (not a and     b and     c)    -- fila 011
    or (    a and not b and     c)    -- fila 101
    or (    a and     b and not c)    -- fila 110
    or (    a and     b and     c);   -- fila 111
end architecture rtl;
