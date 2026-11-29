-- Flip-flop D: 1 bit de memoria. En cada flanco de subida de clk, q copia d.
-- Entre flancos, q no cambia aunque d cambie.
library ieee;
use ieee.std_logic_1164.all;

entity ffd is
  port (
    clk : in  std_logic;
    d   : in  std_logic;
    q   : out std_logic
  );
end entity ffd;

architecture rtl of ffd is
begin
  process (clk)                   -- despierta con cada cambio de clk...
  begin
    if rising_edge(clk) then      -- ...pero solo hace algo en el flanco de subida
      q <= d;
    end if;
  end process;
end architecture rtl;
