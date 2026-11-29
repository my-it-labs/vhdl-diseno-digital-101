-- Decodificador BCD -> display de 7 segmentos.
--   d   : una cifra decimal en BCD, de 0 a 9 (4 bits). De 10 a 15 no son cifras: display apagado.
--   seg : 7 bits, uno por segmento, en el orden "abcdefg"  (seg(6) = a ... seg(0) = g)
--         ACTIVO A NIVEL BAJO: '0' enciende el segmento, '1' lo apaga
--
--      a
--     ---
--  f |   | b
--     -g-
--  e |   | c
--     ---
--      d
library ieee;
use ieee.std_logic_1164.all;

entity bcd7 is
  port (
    d   : in  std_logic_vector(3 downto 0);   -- cifra 0..9 en binario
    seg : out std_logic_vector(6 downto 0)    -- segmentos a..g (activo bajo)
  );
end entity bcd7;

architecture rtl of bcd7 is
begin

  -- with ... select: la TABLA DE VERDAD escrita tal cual, una fila por entrada
  with d select seg <=
    --  abcdefg
    "0000001" when "0000",   -- 0: todos menos g
    "1001111" when "0001",   -- 1: b c
    "0010010" when "0010",   -- 2: a b d e g
    "0000110" when "0011",   -- 3: a b c d g
    "1001100" when "0100",   -- 4: b c f g
    "0100100" when "0101",   -- 5: a c d f g
    "0100000" when "0110",   -- 6: a c d e f g
    "0001111" when "0111",   -- 7: a b c
    "0000000" when "1000",   -- 8: todos
    "0000100" when "1001",   -- 9: a b c d f g
    "1111111" when others;   -- 10..15 (y 'U', 'X'...): display apagado

end architecture rtl;
