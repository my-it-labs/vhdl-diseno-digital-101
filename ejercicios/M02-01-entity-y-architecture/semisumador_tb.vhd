-- Testbench del semisumador: recorre la tabla de verdad completa (4 casos).
-- Es la ESPECIFICACIÓN: si un caso falla, se arregla el diseño, no el testbench.
--   a + b = (cout s)
library ieee;
use ieee.std_logic_1164.all;

entity semisumador_tb is        -- sin puertos: el testbench es el mundo exterior
end entity semisumador_tb;

architecture sim of semisumador_tb is
  constant T : time := 10 ns;   -- duración de cada caso
  signal a, b, s, cout : std_logic;
begin

  dut: entity work.semisumador  -- la entidad está en work porque se analizó antes
    port map (a => a, b => b, s => s, cout => cout);

  estimulos: process
    -- Aplica un caso, espera y compara las salidas con lo esperado
    procedure probar(va, vb, es, ecout : std_logic) is
    begin
      a <= va;
      b <= vb;
      wait for T;               -- el tiempo solo avanza con wait
      assert s = es and cout = ecout
        report "a=" & to_string(va) & " b=" & to_string(vb)
             & ": se esperaba cout=" & to_string(ecout) & " s=" & to_string(es)
             & ", pero el circuito da cout=" & to_string(cout) & " s=" & to_string(s)
        severity error;
    end procedure;
  begin
    --      a    b    s    cout       a + b = cout s
    probar('0', '0', '0', '0');   --  0 + 0 = 0  (0) 00
    probar('0', '1', '1', '0');   --  0 + 1 = 1  (0) 01
    probar('1', '0', '1', '0');   --  1 + 0 = 1  (0) 01
    probar('1', '1', '0', '1');   --  1 + 1 = 2  (1) 10
    wait for T;                   -- deja visible el último caso en las ondas

    report "semisumador: 4 casos OK";
    std.env.finish;               -- fin de la simulación
  end process estimulos;

end architecture sim;
