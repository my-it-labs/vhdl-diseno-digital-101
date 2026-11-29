-- Solución: decodificador hexadecimal -> 7 segmentos con una ROM constante.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;                 -- unsigned y to_integer: para usar d como índice

entity hex7 is
  port (
    d   : in  std_logic_vector(3 downto 0);   -- número 0..F
    seg : out std_logic_vector(6 downto 0)    -- segmentos a..g (activo bajo)
  );
end entity hex7;

architecture rtl of hex7 is
  -- Un tipo «tabla de 16 filas de 7 bits» y la tabla, constante: una ROM
  type tabla_t is array (0 to 15) of std_logic_vector(6 downto 0);
  constant TABLA : tabla_t := (
  --  abcdefg
    "0000001",   -- 0
    "1001111",   -- 1
    "0010010",   -- 2
    "0000110",   -- 3
    "1001100",   -- 4
    "0100100",   -- 5
    "0100000",   -- 6
    "0001111",   -- 7
    "0000000",   -- 8
    "0000100",   -- 9
    "0001000",   -- A: a b c e f g
    "1100000",   -- b: c d e f g
    "0110001",   -- C: a d e f
    "1000010",   -- d: b c d e g
    "0110000",   -- E: a d e f g
    "0111000");  -- F: a e f g
begin

  -- d es un vector de bits: unsigned(d) lo lee como número y to_integer lo pasa a índice
  seg <= TABLA(to_integer(unsigned(d)));

end architecture rtl;
