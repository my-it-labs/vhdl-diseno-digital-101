-- Puerta AND (y una XOR de regalo): el "hola mundo" del hardware.
--   y = a AND b
--   z = a XOR b
library ieee;
use ieee.std_logic_1164.all;

entity puerta_and is            -- ENTITY: la caja negra, solo sus patillas
  port (
    a, b : in  std_logic;       -- dos entradas de 1 bit
    y    : out std_logic;       -- a AND b
    z    : out std_logic        -- a XOR b
  );
end entity puerta_and;

architecture rtl of puerta_and is   -- ARCHITECTURE: lo que hay dentro
begin
  y <= a and b;                 -- asignación concurrente: un cable siempre activo
  z <= a xor b;
end architecture rtl;
