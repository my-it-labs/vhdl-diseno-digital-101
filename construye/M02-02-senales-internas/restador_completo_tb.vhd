-- Testbench del restador completo: la ESPECIFICACIÓN de lo que construyes (8 casos).
--   a - b - bin = d, con préstamo bout
--   El resultado se lee como (bout d) en complemento a 2: 0 - 1 - 1 = -2 = 10
library ieee;
use ieee.std_logic_1164.all;

entity restador_completo_tb is
end entity restador_completo_tb;

architecture sim of restador_completo_tb is
  constant T : time := 10 ns;   -- duración de cada caso
  signal a, b, bin, d, bout : std_logic;
begin

  dut: entity work.restador_completo
    port map (a => a, b => b, bin => bin, d => d, bout => bout);

  estimulos: process
    -- Aplica un caso, espera y compara las salidas con lo esperado
    procedure probar(va, vb, vbin, ed, ebout : std_logic) is
    begin
      a   <= va;
      b   <= vb;
      bin <= vbin;
      wait for T;
      assert d = ed and bout = ebout
        report "a=" & to_string(va) & " b=" & to_string(vb) & " bin=" & to_string(vbin)
             & ": se esperaba bout=" & to_string(ebout) & " d=" & to_string(ed)
             & ", pero el circuito da bout=" & to_string(bout) & " d=" & to_string(d)
        severity error;
    end procedure;
  begin
    --      a    b    bin  d    bout       a - b - bin = bout d
    probar('0', '0', '0', '0', '0');   --  0 - 0 - 0 =  0  (0) 0
    probar('0', '0', '1', '1', '1');   --  0 - 0 - 1 = -1  (1) 1
    probar('0', '1', '0', '1', '1');   --  0 - 1 - 0 = -1  (1) 1
    probar('0', '1', '1', '0', '1');   --  0 - 1 - 1 = -2  (1) 0
    probar('1', '0', '0', '1', '0');   --  1 - 0 - 0 =  1  (0) 1
    probar('1', '0', '1', '0', '0');   --  1 - 0 - 1 =  0  (0) 0
    probar('1', '1', '0', '0', '0');   --  1 - 1 - 0 =  0  (0) 0
    probar('1', '1', '1', '1', '1');   --  1 - 1 - 1 = -1  (1) 1
    wait for T;                        -- deja visible el último caso en las ondas

    report "restador_completo: 8 casos OK";
    std.env.finish;
  end process estimulos;

end architecture sim;
