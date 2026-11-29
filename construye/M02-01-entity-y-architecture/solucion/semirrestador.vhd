-- Semirrestador (solución): resta dos bits.
--   a - b = d, con préstamo bout ("pido una prestada" cuando a < b)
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
  -- La diferencia de un bit es 1 cuando a y b son distintos: la misma XOR que la suma
  d <= a xor b;

  -- --- PASO 3: el préstamo bout ----------------------------------------
  -- Hay que pedir prestado solo en 0 - 1: a vale 0 y b vale 1
  bout <= (not a) and b;

end architecture rtl;
