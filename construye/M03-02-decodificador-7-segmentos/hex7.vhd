-- Constrúyelo tú: un decodificador HEXADECIMAL -> 7 segmentos (0..9 y A b C d E F),
-- escrito como una ROM: una tabla constante de 16 filas que se lee con d como índice.
--   d   : número de 4 bits (0..15)
--   seg : "abcdefg" (seg(6) = a ... seg(0) = g), ACTIVO A NIVEL BAJO ('0' enciende)
--
--      a
--     ---
--  f |   | b
--     -g-
--  e |   | c
--     ---
--      d
-- Simúlalo (en esta carpeta):
--   mkdir -p build
--   ghdl -a --std=08 --workdir=build hex7.vhd hex7_tb.vhd
--   ghdl -e --std=08 --workdir=build hex7_tb
--   ghdl -r --std=08 --workdir=build hex7_tb --assert-level=error --wave=build/wave.ghw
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
  -- --- PASO 2: la tabla (ROM) de 16 filas ------------------------------
  -- (pega aquí el bloque del paso 2)
begin

  -- --- PASO 3: leer la fila d de la tabla ------------------------------
  -- (pega aquí el bloque del paso 3)

end architecture rtl;
