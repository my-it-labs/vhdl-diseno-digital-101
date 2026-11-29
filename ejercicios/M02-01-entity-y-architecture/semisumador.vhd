-- Semisumador: suma dos bits.
--   a + b = (cout s) en binario
--   s    = a XOR b   (bit de suma)
--   cout = a AND b   (acarreo: "me llevo una")
library ieee;
use ieee.std_logic_1164.all;

entity semisumador is           -- ENTITY: las patillas de la caja
  port (
    a, b : in  std_logic;       -- bits a sumar
    s    : out std_logic;       -- suma
    cout : out std_logic        -- acarreo de salida
  );
end entity semisumador;

architecture rtl of semisumador is  -- ARCHITECTURE "rtl": lo que hay dentro
  -- zona de declaraciones (aquí no hace falta ninguna)
begin
  s    <= a xor b;              -- dos sentencias concurrentes: dos puertas
  cout <= a and b;
end architecture rtl;
