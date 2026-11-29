-- Testbench del semisumador: recorre la tabla de verdad completa (4 casos).
-- Prueba la pieza SOLA: si falla aquí, el fallo está en el semisumador, no en lo que lo usa.
library ieee;
use ieee.std_logic_1164.all;

entity semisumador_tb is
end entity semisumador_tb;

architecture sim of semisumador_tb is
  constant T : time := 10 ns;              -- duración de cada caso
  signal a, b, s, cout : std_logic;
begin

  dut: entity work.semisumador
    port map (a => a, b => b, s => s, cout => cout);

  estimulos: process
    -- Aplica un caso y compara (cout s) con lo esperado
    procedure probar(va, vb, ecout, es : std_logic) is
    begin
      a <= va;
      b <= vb;
      wait for T;
      assert cout = ecout and s = es
        report "a=" & to_string(va) & " b=" & to_string(vb)
             & ": se esperaba " & to_string(ecout) & to_string(es)
             & " pero el circuito da " & to_string(cout) & to_string(s)
        severity error;
    end procedure;
  begin
    --      a    b    cout s        a + b = n   (cout) s
    probar('0', '0', '0', '0');  -- 0 + 0 = 0   (0) 0
    probar('0', '1', '0', '1');  -- 0 + 1 = 1   (0) 1
    probar('1', '0', '0', '1');  -- 1 + 0 = 1   (0) 1
    probar('1', '1', '1', '0');  -- 1 + 1 = 2   (1) 0
    wait for T;                  -- deja visible el último caso en las ondas

    report "semisumador: 4 casos OK";
    std.env.finish;
  end process estimulos;

end architecture sim;
