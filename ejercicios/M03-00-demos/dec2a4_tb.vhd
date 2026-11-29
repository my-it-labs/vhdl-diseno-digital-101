-- Testbench de la demo dec2a4: los 4 valores de la entrada.
library ieee;
use ieee.std_logic_1164.all;

entity dec2a4_tb is
end entity dec2a4_tb;

architecture sim of dec2a4_tb is
  constant T : time := 10 ns;
  signal e : std_logic_vector(1 downto 0);
  signal s : std_logic_vector(3 downto 0);
begin
  dut: entity work.dec2a4 port map (e => e, s => s);

  estimulos: process
    procedure probar(ve : std_logic_vector(1 downto 0); es : std_logic_vector(3 downto 0)) is
    begin
      e <= ve;
      wait for T;
      assert s = es
        report "e=" & to_string(ve) & ": se esperaba s=" & to_string(es)
             & ", pero el circuito da s=" & to_string(s)
        severity error;
      report "e=" & to_string(ve) & " -> s=" & to_string(s);   -- para verlo en la terminal
    end procedure;
  begin
    probar("00", "0001");
    probar("01", "0010");
    probar("10", "0100");
    probar("11", "1000");
    wait for T;
    report "dec2a4: 4 casos OK";
    std.env.finish;
  end process estimulos;
end architecture sim;
