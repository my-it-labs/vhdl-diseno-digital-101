-- Solución: ALU de 4 bits como multiplexor de operaciones.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;                         -- unsigned, resize, + y - con números

entity alu4 is
  port (
    a, b : in  unsigned(3 downto 0);              -- operandos de 4 bits (0..15)
    op   : in  std_logic_vector(1 downto 0);      -- qué operación sale
    y    : out unsigned(4 downto 0)               -- resultado de 5 bits
  );
end entity alu4;

architecture rtl of alu4 is
  -- Un resultado por operación, todos de 5 bits como y
  signal suma, resta, r_and, r_xor : unsigned(4 downto 0);
begin

  -- resize ANTES de operar: a y b pasan a 5 bits y el acarreo cabe en el bit 4
  suma  <= resize(a, 5) + resize(b, 5);
  resta <= resize(a, 5) - resize(b, 5);   -- módulo 32: 3 - 5 = 30

  -- Bit a bit: el resultado tiene 4 bits; resize lo completa con un 0 delante
  r_and <= resize(a and b, 5);
  r_xor <= resize(a xor b, 5);

  -- op elige cuál de los cuatro resultados sale
  with op select y <=
    suma  when "00",
    resta when "01",
    r_and when "10",
    r_xor when others;

end architecture rtl;
