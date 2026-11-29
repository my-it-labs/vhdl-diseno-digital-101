-- Testbench de detector: mantiene el botón 4 ciclos y comprueba que el pulso dura 1 ciclo.
library ieee;
use ieee.std_logic_1164.all;

entity detector_tb is
end entity detector_tb;

architecture sim of detector_tb is
  constant T : time := 10 ns;                -- periodo del reloj
  signal clk   : std_logic := '0';
  signal rst   : std_logic := '1';           -- empieza en reset
  signal boton : std_logic := '0';
  signal pulso : std_logic;
  signal fin   : boolean := false;
begin

  clk <= not clk after T/2 when not fin;

  dut: entity work.detector
    port map (clk => clk, rst => rst, boton => boton, pulso => pulso);

  estimulos: process
    variable unos : natural := 0;            -- ciclos con pulso = 1
  begin
    wait until rising_edge(clk); wait for 1 ns;
    rst <= '0';
    boton <= '1';                            -- botón pulsado durante 4 ciclos
    for ciclo in 1 to 6 loop
      if ciclo = 5 then boton <= '0'; end if;   -- en el ciclo 5 se suelta
      wait until rising_edge(clk); wait for 1 ns;
      report "ciclo " & to_string(ciclo) & ": boton=" & to_string(boton) & " pulso=" & to_string(pulso);
      if pulso = '1' then unos := unos + 1; end if;
    end loop;
    assert unos = 1
      report "se esperaba pulso=1 durante 1 ciclo, pero el circuito lo da durante " & to_string(unos)
      severity error;
    wait for T;

    report "detector: 4 ciclos pulsado = 1 pulso OK";
    fin <= true;
    std.env.finish;
  end process estimulos;

end architecture sim;
