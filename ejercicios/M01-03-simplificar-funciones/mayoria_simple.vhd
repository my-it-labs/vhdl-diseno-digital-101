-- Función mayoría de 3 entradas, SIMPLIFICADA por Karnaugh:
-- tres grupos de dos unos en el mapa -> tres términos de dos variables.
--   m = ab + ac + bc
-- Es el acarreo de salida (cout) de un sumador completo.
library ieee;
use ieee.std_logic_1164.all;

entity mayoria_simple is
  port (
    a, b, c : in  std_logic;
    m       : out std_logic     -- 1 si al menos dos entradas valen 1
  );
end entity mayoria_simple;

architecture rtl of mayoria_simple is
begin
  m <= (a and b) or (a and c) or (b and c);
end architecture rtl;
