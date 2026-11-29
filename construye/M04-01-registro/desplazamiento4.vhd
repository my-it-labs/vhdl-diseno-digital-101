-- Constrúyelo tú: registro de desplazamiento de 4 bits.
--   En cada flanco de subida de clk:
--     rst = '1' -> q = "0000"
--     rst = '0' -> todos los bits se mueven una posición a la IZQUIERDA y din ENTRA POR LA DERECHA
--                  (por q(0)); el bit q(3) sale y se pierde.
--       q = 0000, din = 1  ->  0001  ->  (din = 0)  0010  ->  (din = 1)  0101
--
-- Simúlalo desde esta carpeta (construye/M04-01-registro):
--   mkdir -p build
--   ghdl -a --std=08 --workdir=build desplazamiento4.vhd desplazamiento4_tb.vhd
--   ghdl -e --std=08 --workdir=build desplazamiento4_tb
--   ghdl -r --std=08 --workdir=build desplazamiento4_tb --assert-level=error --wave=build/wave.ghw
library ieee;
use ieee.std_logic_1164.all;

entity desplazamiento4 is
  port (
    clk : in  std_logic;                      -- reloj
    rst : in  std_logic;                      -- reset síncrono, activo a '1'
    din : in  std_logic;                      -- bit que entra por la derecha
    q   : out std_logic_vector(3 downto 0)    -- los 4 últimos bits que han entrado
  );
end entity desplazamiento4;

architecture rtl of desplazamiento4 is
  -- --- PASO 2: las señales internas -------------------------------------
  -- (pega aquí el bloque del paso 2)
begin

  -- --- PASO 3: la salida -----------------------------------------------
  -- (pega aquí el bloque del paso 3)

  -- --- PASO 4: el registro, con reset ------------------------------------
  -- (pega aquí el bloque del paso 4)

  -- --- PASO 5: el desplazamiento -----------------------------------------
  -- (pega aquí el bloque del paso 5)

end architecture rtl;
