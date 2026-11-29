-- Prescaler: cuenta ciclos de 0 a N-1 y pone tick a '1' durante UN ciclo cada N ciclos.
-- tick es un ENABLE (una señal de "ahora sí"), no un reloj: quien lo use lo lee en el flanco de clk.
library ieee;
use ieee.std_logic_1164.all;

entity prescaler is
  generic (
    N : positive := 5             -- ciclos entre ticks
  );
  port (
    clk  : in  std_logic;
    rst  : in  std_logic;         -- reset síncrono
    tick : out std_logic          -- '1' un ciclo de cada N
  );
end entity prescaler;

architecture rtl of prescaler is
  signal cuenta : natural range 0 to N - 1 := 0;
begin
  process (clk)
  begin
    if rising_edge(clk) then
      tick <= '0';                -- por defecto, sin tick
      if rst = '1' then
        cuenta <= 0;
      elsif cuenta = N - 1 then
        cuenta <= 0;
        tick   <= '1';            -- un ciclo a '1' al dar la vuelta
      else
        cuenta <= cuenta + 1;
      end if;
    end if;
  end process;
end architecture rtl;
