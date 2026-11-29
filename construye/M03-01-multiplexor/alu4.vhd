-- Constrúyelo tú: una ALU de 4 bits. Una ALU es un MULTIPLEXOR DE OPERACIONES:
-- el circuito calcula las cuatro operaciones a la vez y op elige cuál sale por y.
--   op = "00" -> y = a + b            (5 bits: el bit 4 es el acarreo)
--   op = "01" -> y = a - b            (módulo 32: 3 - 5 = 30)
--   op = "10" -> y = a and b          (bit a bit)
--   op = "11" -> y = a xor b          (bit a bit)
-- Simúlalo (en esta carpeta):
--   mkdir -p build
--   ghdl -a --std=08 --workdir=build alu4.vhd alu4_tb.vhd
--   ghdl -e --std=08 --workdir=build alu4_tb
--   ghdl -r --std=08 --workdir=build alu4_tb --assert-level=error --wave=build/wave.ghw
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
  -- --- PASO 2: una señal interna por operación -------------------------
  -- (pega aquí el bloque del paso 2)
begin

  -- --- PASO 3: suma y resta --------------------------------------------
  -- (pega aquí el bloque del paso 3)

  -- --- PASO 4: and y xor -----------------------------------------------
  -- (pega aquí el bloque del paso 4)

  -- --- PASO 5: el multiplexor de operaciones ---------------------------
  -- (pega aquí el bloque del paso 5)

end architecture rtl;
