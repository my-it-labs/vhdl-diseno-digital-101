-- Demo del M03: decodificador 2 a 4. Cada valor de la entrada enciende UNA salida (one-hot).
library ieee;
use ieee.std_logic_1164.all;

entity dec2a4 is
  port (
    e : in  std_logic_vector(1 downto 0);
    s : out std_logic_vector(3 downto 0)
  );
end entity dec2a4;

architecture rtl of dec2a4 is
begin
  with e select s <=           -- la tabla de verdad, una fila por valor de e
    "0001" when "00",
    "0010" when "01",
    "0100" when "10",
    "1000" when others;
end architecture rtl;
