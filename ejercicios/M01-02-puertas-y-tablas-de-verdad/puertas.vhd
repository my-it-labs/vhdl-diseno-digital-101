-- Tres puertas lógicas básicas, una por salida:
--   y_and = a AND b
--   y_or  = a OR  b
--   y_not = NOT a        (la NOT solo tiene una entrada: b no interviene)
library ieee;
use ieee.std_logic_1164.all;

entity puertas is
  port (
    a, b  : in  std_logic;      -- dos entradas de 1 bit
    y_and : out std_logic;      -- a AND b
    y_or  : out std_logic;      -- a OR b
    y_not : out std_logic       -- NOT a
  );
end entity puertas;

architecture rtl of puertas is
begin
  y_and <= a and b;             -- 1 solo si las dos valen 1
  y_or  <= a or b;              -- 1 si alguna vale 1
  y_not <= not a;               -- lo contrario de a
end architecture rtl;
