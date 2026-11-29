-- Multiplexor 4 a 1 de 4 bits, escrito con una asignación selectiva (with ... select).
-- Mismas patillas que mux4: es el mismo circuito, descrito como una TABLA.
-- Todas las opciones están al mismo nivel (sin prioridad) y tienen que estar TODAS.
library ieee;
use ieee.std_logic_1164.all;

entity mux4_sel is
  port (
    a, b, c, d : in  std_logic_vector(3 downto 0);   -- cuatro buses de entrada
    sel        : in  std_logic_vector(1 downto 0);   -- cuál de los cuatro pasa
    y          : out std_logic_vector(3 downto 0)    -- el bus elegido
  );
end entity mux4_sel;

architecture rtl of mux4_sel is
begin
  with sel select y <=
    a when "00",
    b when "01",
    c when "10",
    d when others;              -- others: "11" y el resto de combinaciones de std_logic
end architecture rtl;
