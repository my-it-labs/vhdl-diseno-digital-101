-- Testbench del semirrestador: la ESPECIFICACIÓN de lo que construyes (4 casos).
--   a - b = d, con préstamo bout
--   El resultado se lee como el número de 2 bits (bout d) en complemento a 2: 0 - 1 = -1 = 11
library ieee;
use ieee.std_logic_1164.all;

entity semirrestador_tb is
end entity semirrestador_tb;

architecture sim of semirrestador_tb is
  constant T : time := 10 ns;   -- duración de cada caso
  signal a, b, d, bout : std_logic;
begin

  dut: entity work.semirrestador
    port map (a => a, b => b, d => d, bout => bout);

  estimulos: process
    -- Aplica un caso, espera y compara las salidas con lo esperado
    procedure probar(va, vb, ed, ebout : std_logic) is
    begin
      a <= va;
      b <= vb;
      wait for T;
      assert d = ed and bout = ebout
        report "a=" & to_string(va) & " b=" & to_string(vb)
             & ": se esperaba bout=" & to_string(ebout) & " d=" & to_string(ed)
             & ", pero el circuito da bout=" & to_string(bout) & " d=" & to_string(d)
        severity error;
    end procedure;
  begin
    --      a    b    d    bout       a - b = bout d
    probar('0', '0', '0', '0');   --  0 - 0 =  0  (0) 0
    probar('0', '1', '1', '1');   --  0 - 1 = -1  (1) 1   pide prestado
    probar('1', '0', '1', '0');   --  1 - 0 =  1  (0) 1
    probar('1', '1', '0', '0');   --  1 - 1 =  0  (0) 0
    wait for T;                   -- deja visible el último caso en las ondas

    report "semirrestador: 4 casos OK";
    std.env.finish;
  end process estimulos;

end architecture sim;
