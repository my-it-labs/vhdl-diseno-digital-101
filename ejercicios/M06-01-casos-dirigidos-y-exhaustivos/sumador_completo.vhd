-- Sumador completo: suma dos bits y el acarreo que llega.
--   a + b + cin = (cout s) en binario
-- Hecho con dos semisumadores y una puerta OR.
library ieee;
use ieee.std_logic_1164.all;

entity sumador_completo is
  port (
    a, b : in  std_logic;   -- bits a sumar
    cin  : in  std_logic;   -- acarreo de la columna anterior
    s    : out std_logic;   -- suma
    cout : out std_logic    -- acarreo de salida a la columna siguiente
  );
end entity sumador_completo;

architecture rtl of sumador_completo is
  signal s1, c1, c2 : std_logic;  -- cables internos
begin
  -- primer semisumador: a + b
  semisumador_01: entity work.semisumador
    port map (a => a, b => b, s => s1, cout => c1);
  -- segundo semisumador: (a + b) + cin
  semisumador_02: entity work.semisumador
    port map (a => s1, b => cin, s => s, cout => c2);

  -- hay acarreo si lo genera cualquiera de los dos semisumadores
  acarreo_salida: cout <= c1 or c2;
end architecture rtl;
