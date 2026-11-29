-- Testbench del sumador completo: recorre la tabla de verdad completa (8 casos).
--   a + b + cin = (cout s) en binario
library ieee;
use ieee.std_logic_1164.all;

entity sumador_completo_tb is
end entity sumador_completo_tb;

architecture sim of sumador_completo_tb is
  constant T : time := 10 ns;              -- duración de cada caso
  signal a, b, cin, s, cout : std_logic;
begin

  dut: entity work.sumador_completo
    port map (a => a, b => b, cin => cin, s => s, cout => cout);

  estimulos: process
    -- Aplica un caso y compara (cout s) con lo esperado
    procedure probar(va, vb, vcin, ecout, es : std_logic) is
    begin
      a   <= va;
      b   <= vb;
      cin <= vcin;
      wait for T;
      assert cout = ecout and s = es
        report "a=" & to_string(va) & " b=" & to_string(vb) & " cin=" & to_string(vcin)
             & ": se esperaba " & to_string(ecout) & to_string(es)
             & " pero el circuito da " & to_string(cout) & to_string(s)
        severity error;
    end procedure;
  begin
    --      a    b    cin  cout s        a + b + cin = n   (cout) s
    probar('0', '0', '0', '0', '0');  -- 0 + 0 + 0 = 0   (0) 0
    probar('0', '0', '1', '0', '1');  -- 0 + 0 + 1 = 1   (0) 1
    probar('0', '1', '0', '0', '1');  -- 0 + 1 + 0 = 1   (0) 1
    probar('0', '1', '1', '1', '0');  -- 0 + 1 + 1 = 2   (1) 0
    probar('1', '0', '0', '0', '1');  -- 1 + 0 + 0 = 1   (0) 1
    probar('1', '0', '1', '1', '0');  -- 1 + 0 + 1 = 2   (1) 0
    probar('1', '1', '0', '1', '0');  -- 1 + 1 + 0 = 2   (1) 0
    probar('1', '1', '1', '1', '1');  -- 1 + 1 + 1 = 3   (1) 1
    wait for T;                       -- deja visible el último caso en las ondas

    report "sumador_completo: 8 casos OK";
    std.env.finish;
  end process estimulos;

end architecture sim;
