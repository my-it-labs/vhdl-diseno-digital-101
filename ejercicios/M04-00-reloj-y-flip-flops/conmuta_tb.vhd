-- Testbench de conmuta: tras el reset, q alterna 1, 0, 1, 0 en cada flanco de subida.
library ieee;
use ieee.std_logic_1164.all;

entity conmuta_tb is
end entity conmuta_tb;

architecture sim of conmuta_tb is
  constant T : time := 10 ns;
  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal q   : std_logic;
  signal fin : boolean := false;
begin

  clk <= not clk after T / 2 when not fin;

  dut: entity work.conmuta port map (clk => clk, rst => rst, q => q);

  estimulos: process
    procedure flanco(esperado : std_logic) is
    begin
      wait until rising_edge(clk);
      wait for 1 ns;
      report "flanco: rst=" & to_string(rst) & " q=" & to_string(q);
      assert q = esperado
        report "se esperaba q=" & to_string(esperado) & ", pero el circuito da q=" & to_string(q)
        severity error;
    end procedure;
  begin
    flanco('0');                  -- reset: q a 0
    rst <= '0';
    flanco('1');                  -- y a partir de aquí, alterna
    flanco('0');
    flanco('1');
    flanco('0');
    wait for T;

    report "conmuta: 5 flancos OK";
    fin <= true;
    wait;
  end process estimulos;

end architecture sim;
