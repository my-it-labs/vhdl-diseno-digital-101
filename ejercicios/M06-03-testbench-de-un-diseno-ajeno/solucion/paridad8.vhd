-- Detector de paridad de 8 bits (CORREGIDO: el bucle recorre los 8 bits).
--
-- ESPECIFICACIÓN (lo que el equipo promete):
--   Entrada:  d     : std_logic_vector(7 downto 0)  -- un byte cualquiera, 0..255
--   Salidas:  par   : std_logic   -- '1' si el número de bits a '1' de d es PAR (0, 2, 4, 6 u 8)
--             impar : std_logic   -- '1' si el número de bits a '1' de d es IMPAR (1, 3, 5 o 7)
--   En todo momento vale '1' exactamente una de las dos salidas.
--   Ejemplos:  d = 00000000 -> 0 unos -> par = 1, impar = 0
--              d = 00000111 -> 3 unos -> par = 0, impar = 1
--              d = 00011000 -> 2 unos -> par = 1, impar = 0
--
-- Uso típico: un bit de paridad detecta si un byte se ha corrompido al transmitirlo.
library ieee;
use ieee.std_logic_1164.all;

entity paridad8 is
  port (
    d     : in  std_logic_vector(7 downto 0);   -- byte de entrada
    par   : out std_logic;                      -- '1' si hay un número par de unos
    impar : out std_logic                       -- '1' si hay un número impar de unos
  );
end entity paridad8;

architecture rtl of paridad8 is
begin
  -- La paridad es la XOR de todos los bits: vale '1' si hay un número impar de unos
  calcular: process (d)
    variable x : std_logic;
  begin
    x := '0';
    for i in 0 to 7 loop        -- recorre los 8 bits de d (antes: 0 to 6, se dejaba d(7) fuera)
      x := x xor d(i);
    end loop;
    impar <= x;
    par   <= not x;
  end process calcular;
end architecture rtl;
