-- Demo del M03: el multiplexor más pequeño, 2 a 1 de 1 bit, con una asignación condicional.
library ieee;
use ieee.std_logic_1164.all;

entity mux2 is
  port (
    a, b, s : in  std_logic;
    y       : out std_logic    -- y = a si s = '0'; y = b si s = '1'
  );
end entity mux2;

architecture rtl of mux2 is
begin
  y <= b when s = '1' else a;  -- el «ternario» de VHDL
end architecture rtl;
