--------------------------------------------------------------------------------
-- base_tiempos: genera un pulso de habilitación (tick) cada CICLOS ciclos de reloj.
--
-- Qué hace:  cuenta ciclos de clk de 0 a CICLOS-1; en la vuelta pone tick a '1'
--            durante UN ciclo. tick es un ENABLE, no un reloj: quien lo use lo lee
--            en el flanco de clk (nunca rising_edge(tick)).
-- Generics:  CICLOS  ciclos de reloj entre dos ticks (50 -> un tick cada 500 ns a 100 MHz)
-- Puertos:   clk   reloj del sistema
--            rst   reset síncrono, activo a nivel alto
--            tick  '1' un ciclo de cada CICLOS
-- Tiempos:   el primer tick llega CICLOS + 1 flancos después de soltar rst.
-- Se prueba sola con base_tiempos_tb.vhd.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity base_tiempos is
  generic (
    CICLOS : positive := 50
  );
  port (
    clk  : in  std_logic;
    rst  : in  std_logic;
    tick : out std_logic
  );
end entity base_tiempos;

architecture rtl of base_tiempos is
  signal ciclos_r : integer range 0 to CICLOS - 1;   -- ciclos contados desde el último tick
  signal tick_r   : std_logic;                       -- registrado: dura un ciclo exacto
begin

  divisor: process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        ciclos_r <= 0;
        tick_r   <= '0';
      elsif ciclos_r = CICLOS - 1 then
        ciclos_r <= 0;
        tick_r   <= '1';                             -- vuelta completa: un tick
      else
        ciclos_r <= ciclos_r + 1;
        tick_r   <= '0';
      end if;
    end if;
  end process divisor;

  tick <= tick_r;

end architecture rtl;
