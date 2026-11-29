-- Testbench de base_tiempos: la pieza SOLA, con un divisor pequeño (CICLOS = 5) para que se
-- vea entero en las ondas. Comprueba que tick dura un ciclo y llega cada CICLOS ciclos.
library ieee;
use ieee.std_logic_1164.all;

entity base_tiempos_tb is
end entity base_tiempos_tb;

architecture sim of base_tiempos_tb is
  constant T      : time := 10 ns;               -- periodo del reloj
  constant CICLOS : positive := 5;               -- divisor que se prueba
  signal clk  : std_logic := '0';
  signal rst  : std_logic := '1';
  signal tick : std_logic;
  signal fin  : boolean := false;
begin

  clk <= not clk after T/2 when not fin;

  dut: entity work.base_tiempos
    generic map (CICLOS => CICLOS)
    port map (clk => clk, rst => rst, tick => tick);

  estimulos: process
    variable subida : time;
  begin
    wait for 2 * T;
    rst <= '0';
    wait until tick = '1';                       -- primer tick
    for n in 1 to 3 loop                         -- tres ticks seguidos
      subida := now;
      wait until tick = '0';
      assert now - subida = T
        report "tick " & to_string(n) & ": se esperaba un ancho de " & to_string(T)
             & " pero el circuito da " & to_string(now - subida)
        severity error;
      wait until tick = '1' for 2 * CICLOS * T;
      assert now - subida = CICLOS * T
        report "tick " & to_string(n) & ": se esperaba un periodo de " & to_string(CICLOS * T)
             & " pero el circuito da " & to_string(now - subida)
        severity error;
    end loop;

    wait for T;
    report "base_tiempos (CICLOS=" & to_string(CICLOS) & "): 3 ticks OK";
    fin <= true;
    std.env.finish;
  end process estimulos;

end architecture sim;
