-- Sumador de tres bits (ripple carry: el acarreo pasa de columna en columna).
--   a + b + cin = (cout s) en binario
-- Hecho con tres sumadores completos, uno por columna.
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

architecture rtl of sumador_tresbits is
  signal c1, c2 : std_logic;  -- acarreos entre columnas
begin
  -- columna 0 (bit de menos peso)
  sumador_columna01: entity work.sumador_completo
    port map (a => a(0), b => b(0), cin => cin, s => s(0), cout => c1);
  -- columna 1
  sumador_columna02: entity work.sumador_completo
    port map (a => a(1), b => b(1), cin => c1,  s => s(1), cout => c2);
  -- columna 2 (bit de más peso): su acarreo es el cout del sumador
  sumador_columna03: entity work.sumador_completo
    port map (a => a(2), b => b(2), cin => c2,  s => s(2), cout => cout);
end architecture rtl;
