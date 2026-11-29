-- Sumador completo: suma dos bits y el acarreo que llega de la columna anterior.
--   a + b + cin = (cout s) en binario
-- Estructura: dos semisumadores y una puerta OR.
--   semisumador_01 suma a + b; semisumador_02 suma ese resultado + cin;
--   hay acarreo si lo da cualquiera de los dos.
-- Necesita: semisumador.vhd analizado ANTES que este fichero.
library ieee;
use ieee.std_logic_1164.all;

entity sumador_completo is
  port (
    a, b : in  std_logic;    -- bits a sumar
    cin  : in  std_logic;    -- acarreo de la columna anterior
    s    : out std_logic;    -- suma
    cout : out std_logic     -- acarreo de salida a la columna siguiente
  );
end entity sumador_completo;

architecture estructural of sumador_completo is
  signal s1, c1, c2 : std_logic;  -- cables internos entre las dos instancias
begin

  semisumador_01: entity work.semisumador       -- a + b
    port map (a => a, b => b, s => s1, cout => c1);

  semisumador_02: entity work.semisumador       -- (a + b) + cin
    port map (a => s1, b => cin, s => s, cout => c2);

  cout <= c1 or c2;                             -- acarreo de cualquiera de los dos

end architecture estructural;
