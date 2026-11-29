-- Contador de décadas (0, 1, ... 9, 0, 1, ...) (solución de referencia).
--   En cada flanco de subida de clk:
--     rst = '1'            -> q = 0
--     rst = '0', en = '1'  -> q = q + 1, y después de ULTIMO (9) vuelve a 0
--     rst = '0', en = '0'  -> q no cambia
--   fin = '1' cuando q = 9 y en = '1': "en el próximo flanco doy la vuelta". Sirve de enable
--   para un segundo contador (las decenas).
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

  -- Registro: en cada flanco, 0 con reset; "siguiente" si en = '1'; si no, se mantiene
  registro: process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        cuenta <= (others => '0');
      elsif en = '1' then
        cuenta <= siguiente;
      end if;
    end if;
  end process registro;

  q <= cuenta;

  -- Siguiente valor (combinacional): después de ULTIMO viene 0; si no, uno más
  siguiente <= (others => '0') when cuenta = ULTIMO else cuenta + 1;

  -- fin: estamos en el último valor y vamos a contar (combinacional, sin esperar al flanco)
  fin <= '1' when cuenta = ULTIMO and en = '1' else '0';

end architecture rtl;
