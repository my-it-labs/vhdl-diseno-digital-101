-- Sumador de tres bits (ripple carry): tres sumadores completos en cadena.
--   a + b + cin = (cout s) en binario
-- El acarreo de cada columna entra en la siguiente: c1 de la 0 a la 1, c2 de la 1 a la 2.
-- Necesita: semisumador.vhd y sumador_completo.vhd analizados ANTES que este fichero.
library ieee;
use ieee.std_logic_1164.all;

entity sumador_tresbits is
  port (
    a, b : in  std_logic_vector(2 downto 0);  -- números de 3 bits a sumar
    cin  : in  std_logic;                     -- acarreo que llega de un bloque anterior
    s    : out std_logic_vector(2 downto 0);  -- suma (3 bits bajos del resultado)
    cout : out std_logic                      -- acarreo de salida (4.º bit del resultado)
  );
end entity sumador_tresbits;

architecture estructural of sumador_tresbits is
  signal c1, c2 : std_logic;  -- acarreos entre columnas
begin

  sumador_columna01: entity work.sumador_completo     -- columna 0 (bit de menos peso)
    port map (a => a(0), b => b(0), cin => cin, s => s(0), cout => c1);

  sumador_columna02: entity work.sumador_completo     -- columna 1
    port map (a => a(1), b => b(1), cin => c1,  s => s(1), cout => c2);

  sumador_columna03: entity work.sumador_completo     -- columna 2 (bit de más peso)
    port map (a => a(2), b => b(2), cin => c2,  s => s(2), cout => cout);

end architecture estructural;
