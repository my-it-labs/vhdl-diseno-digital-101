-- Testbench del sumador completo (demo del README de M06): la tabla de verdad entera, escrita a mano.
--   a + b + cin = (cout s) en binario: 3 entradas de 1 bit -> 2^3 = 8 casos
library ieee;
use ieee.std_logic_1164.all;

entity sumador_completo_tb is   -- sin puertos: el testbench es el mundo exterior
end entity sumador_completo_tb;

architecture sim of sumador_completo_tb is
  constant T : time := 10 ns;   -- duración de cada caso
  signal a, b, cin, s, cout : std_logic;
begin

  dut: entity work.sumador_completo   -- DUT = Device Under Test, el circuito que se prueba
    port map (a => a, b => b, cin => cin, s => s, cout => cout);

  estimulos: process
    -- Aplica un caso, espera y compara (cout s) con lo esperado
    procedure probar(va, vb, vcin, ecout, es : std_logic) is
    begin
      a   <= va;
      b   <= vb;
      cin <= vcin;
      wait for T;               -- el tiempo solo avanza con wait
      assert cout = ecout and s = es
        report "a=" & to_string(va) & " b=" & to_string(vb) & " cin=" & to_string(vcin)
             & ": se esperaba " & to_string(ecout) & to_string(es)
             & ", pero el circuito da " & to_string(cout) & to_string(s)
        severity error;
    end procedure;
  begin
    --      a    b    cin  cout s        a + b + cin = n  (cout s)
    probar('0', '0', '0', '0', '0');  -- 0 + 0 + 0 = 0   00
    probar('0', '0', '1', '0', '1');  -- 0 + 0 + 1 = 1   01
    probar('0', '1', '0', '0', '1');  -- 0 + 1 + 0 = 1   01
    probar('0', '1', '1', '1', '0');  -- 0 + 1 + 1 = 2   10
    probar('1', '0', '0', '0', '1');  -- 1 + 0 + 0 = 1   01
    probar('1', '0', '1', '1', '0');  -- 1 + 0 + 1 = 2   10
    probar('1', '1', '0', '1', '0');  -- 1 + 1 + 0 = 2   10
    probar('1', '1', '1', '1', '1');  -- 1 + 1 + 1 = 3   11
    wait for T;                       -- deja visible el último caso en las ondas

    report "sumador_completo: 8 casos OK";
    std.env.finish;                   -- fin de la simulación
  end process estimulos;

end architecture sim;
