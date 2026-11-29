-- Semisumador: suma dos bits.
--   a + b = (cout s) en binario
-- Es la pieza más baja de la jerarquía: no instancia nada.
library ieee;
use ieee.std_logic_1164.all;

entity semisumador is
  port (
    a, b : in  std_logic;   -- bits a sumar
    s    : out std_logic;   -- suma
    cout : out std_logic    -- acarreo de salida
  );
end entity semisumador;

architecture rtl of semisumador is
begin
  s    <= a xor b;
  cout <= a and b;
end architecture rtl;
