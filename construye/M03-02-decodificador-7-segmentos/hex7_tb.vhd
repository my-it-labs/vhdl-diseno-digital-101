-- Testbench de hex7: los 16 valores, de 0 a F.
-- Es la ESPECIFICACIÓN: si un caso falla, se arregla el diseño, no el testbench.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity hex7_tb is
end entity hex7_tb;

architecture sim of hex7_tb is
  constant T : time := 10 ns;
  signal d   : std_logic_vector(3 downto 0) := "0000";   -- con valor inicial: to_integer no recibe 'U'
  signal seg : std_logic_vector(6 downto 0);

  type tabla_t is array (0 to 15) of std_logic_vector(6 downto 0);
  constant ESPERADO : tabla_t := (
    "0000001", "1001111", "0010010", "0000110",    -- 0 1 2 3
    "1001100", "0100100", "0100000", "0001111",    -- 4 5 6 7
    "0000000", "0000100", "0001000", "1100000",    -- 8 9 A b
    "0110001", "1000010", "0110000", "0111000");   -- C d E F
  constant NOMBRE : string(1 to 16) := "0123456789AbCdEF";   -- cómo se ve cada valor
begin

  dut: entity work.hex7
    port map (d => d, seg => seg);

  estimulos: process
    variable casos : natural := 0;
  begin
    for i in 0 to 15 loop
      d <= std_logic_vector(to_unsigned(i, 4));
      wait for T;
      assert seg = ESPERADO(i)
        report "d=" & integer'image(i) & " («" & NOMBRE(i + 1) & "»): se esperaba seg="
             & to_string(ESPERADO(i)) & ", pero el circuito da seg=" & to_string(seg)
        severity error;
      casos := casos + 1;
    end loop;
    wait for T;                 -- deja visible el último caso en las ondas

    report "hex7: " & integer'image(casos) & " casos OK";
    std.env.finish;
  end process estimulos;

end architecture sim;
