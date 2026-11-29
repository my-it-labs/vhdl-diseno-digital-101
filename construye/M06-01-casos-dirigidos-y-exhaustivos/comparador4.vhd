-- Comparador de 4 bits sin signo (0..15): el DISEÑO que prueba tu testbench. Está bien: no lo toques.
--   igual = '1' si a = b,   mayor = '1' si a > b,   menor = '1' si a < b
--   En cada combinación de a y b vale '1' exactamente una de las tres salidas.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity comparador4 is
  port (
    a, b  : in  unsigned(3 downto 0);   -- números de 4 bits sin signo
    igual : out std_logic;              -- a = b
    mayor : out std_logic;              -- a > b
    menor : out std_logic               -- a < b
  );
end entity comparador4;

architecture rtl of comparador4 is
begin
  igual <= '1' when a = b else '0';
  mayor <= '1' when a > b else '0';
  menor <= '1' when a < b else '0';
end architecture rtl;
