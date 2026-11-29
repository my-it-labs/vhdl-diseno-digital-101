-- Comparador de 4 bits sin signo, descrito con un PROCESO COMBINACIONAL.
--   igual = '1' si a = b      mayor = '1' si a > b      menor = '1' si a < b
-- Exactamente una de las tres salidas vale '1' en cada momento.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;                 -- unsigned: a y b se comparan como números

entity comparador4 is
  port (
    a, b                : in  unsigned(3 downto 0);   -- dos números de 0 a 15
    igual, mayor, menor : out std_logic
  );
end entity comparador4;

architecture rtl of comparador4 is
begin

  -- process(all): se reevalúa cada vez que cambia CUALQUIER señal que lee (a o b).
  -- No es un programa que se ejecuta una vez: describe un circuito que siempre está calculando.
  comparar: process(all)
  begin
    -- 1) Valores por defecto: así TODAS las salidas reciben valor en TODAS las ramas
    igual <= '0';
    mayor <= '0';
    menor <= '0';
    -- 2) Solo se sube a '1' la que toca (una señal asignada dos veces: gana la última)
    if a = b then
      igual <= '1';
    elsif a > b then
      mayor <= '1';
    else
      menor <= '1';
    end if;
  end process comparar;

end architecture rtl;
