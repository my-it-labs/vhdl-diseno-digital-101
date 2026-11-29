-- Multiplexor 4 a 1 de 4 bits, escrito con una asignación condicional (when ... else).
--   sel = "00" -> y = a      sel = "01" -> y = b
--   sel = "10" -> y = c      sel = "11" -> y = d
-- Las condiciones se miran EN ORDEN: gana la primera que se cumple (hay prioridad).
library ieee;
use ieee.std_logic_1164.all;

entity mux4 is
  port (
    a, b, c, d : in  std_logic_vector(3 downto 0);   -- cuatro buses de entrada
    sel        : in  std_logic_vector(1 downto 0);   -- cuál de los cuatro pasa
    y          : out std_logic_vector(3 downto 0)    -- el bus elegido
  );
end entity mux4;

architecture rtl of mux4 is
begin
  y <= a when sel = "00" else   -- el «ternario» de VHDL, encadenado
       b when sel = "01" else
       c when sel = "10" else
       d;                       -- último else: para todo lo demás ("11", y también 'U', 'X'...)
end architecture rtl;
