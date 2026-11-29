-- Constrúyelo tú: contador de décadas (0, 1, ... 9, 0, 1, ...).
--   En cada flanco de subida de clk:
--     rst = '1'            -> q = 0
--     rst = '0', en = '1'  -> q = q + 1, y después de ULTIMO (9) vuelve a 0
--     rst = '0', en = '0'  -> q no cambia
--   fin = '1' cuando q = 9 y en = '1': "en el próximo flanco doy la vuelta". Sirve de enable
--   para un segundo contador (las decenas).
--
-- Simúlalo desde esta carpeta (construye/M04-02-contador):
--   mkdir -p build
--   ghdl -a --std=08 --workdir=build contador10.vhd contador10_tb.vhd
--   ghdl -e --std=08 --workdir=build contador10_tb
--   ghdl -r --std=08 --workdir=build contador10_tb --assert-level=error --wave=build/wave.ghw
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity contador10 is
  port (
    clk : in  std_logic;                    -- reloj
    rst : in  std_logic;                    -- reset síncrono, activo a '1'
    en  : in  std_logic;                    -- enable: '1' = cuenta en el flanco
    q   : out unsigned(3 downto 0);         -- la cuenta, de 0 a 9
    fin : out std_logic                     -- '1' cuando q = 9 y en = '1'
  );
end entity contador10;

architecture rtl of contador10 is
  constant ULTIMO : natural := 9;                        -- último valor antes de volver a 0
  signal cuenta    : unsigned(3 downto 0) := (others => '0');  -- los 4 flip-flops
  signal siguiente : unsigned(3 downto 0);               -- lo que guardarán en el próximo flanco
begin

  -- --- PASO 2: el registro, con reset y enable --------------------------
  -- (pega aquí el bloque del paso 2)

  -- --- PASO 3: el siguiente valor, con vuelta a 0 ------------------------
  -- (pega aquí el bloque del paso 3)

  -- --- PASO 4: la salida fin ---------------------------------------------
  -- (pega aquí el bloque del paso 4)

end architecture rtl;
