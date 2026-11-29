-- Testbench del prescaler: mide con now cuánto dura cada tick y cuánto hay entre dos ticks.
library ieee;
use ieee.std_logic_1164.all;

entity prescaler_tb is
end entity prescaler_tb;

architecture sim of prescaler_tb is
  constant T : time := 20 ns;     -- reloj de 50 MHz
  constant N : positive := 5;
  signal clk  : std_logic := '0';
  signal rst  : std_logic := '1';
  signal tick : std_logic;
  signal fin  : boolean := false;
begin

  clk <= not clk after T / 2 when not fin;

  dut: entity work.prescaler generic map (N => N) port map (clk => clk, rst => rst, tick => tick);

  estimulos: process
    variable subida, anterior : time := 0 ns;
  begin
    wait for 2 * T;
    rst <= '0';
    for i in 1 to 3 loop
      wait until rising_edge(tick);
      subida := now;
      wait until falling_edge(tick);
      report "tick " & to_string(i) & ": sube en " & to_string(subida / 1 ns) & " ns y dura "
           & to_string((now - subida) / 1 ns) & " ns";
      assert now - subida = T
        report "se esperaba un tick de " & to_string(T / 1 ns) & " ns (un ciclo), pero dura "
             & to_string((now - subida) / 1 ns) & " ns"
        severity error;
      if i > 1 then
        assert subida - anterior = N * T
          report "se esperaban " & to_string(N * T / 1 ns) & " ns entre ticks, pero se miden "
               & to_string((subida - anterior) / 1 ns) & " ns"
          severity error;
      end if;
      anterior := subida;
    end loop;
    wait for T;

    report "prescaler: un tick de 20 ns cada " & to_string(N * T / 1 ns) & " ns OK";
    fin <= true;
    wait;
  end process estimulos;

end architecture sim;
