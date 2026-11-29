-- Testbench de puerta_and: recorre la tabla de verdad completa (4 casos).
-- Es la ESPECIFICACIÓN: si un caso falla, se arregla el diseño, no el testbench.
library ieee;
use ieee.std_logic_1164.all;

entity puerta_and_tb is         -- sin puertos: el testbench es el mundo exterior
end entity puerta_and_tb;

architecture sim of puerta_and_tb is
  constant T : time := 10 ns;   -- duración de cada caso
  signal a, b, y, z : std_logic;
begin

  dut: entity work.puerta_and   -- DUT = Device Under Test, el circuito que se prueba
    port map (a => a, b => b, y => y, z => z);

  estimulos: process
    -- Aplica un caso, espera y compara las salidas con lo esperado
    procedure probar(va, vb, ey, ez : std_logic) is
    begin
      a <= va;
      b <= vb;
      wait for T;               -- el tiempo solo avanza con wait
      assert y = ey and z = ez
        report "a=" & to_string(va) & " b=" & to_string(vb)
             & ": se esperaba y=" & to_string(ey) & " z=" & to_string(ez)
             & ", pero el circuito da y=" & to_string(y) & " z=" & to_string(z)
        severity error;
    end procedure;
  begin
    --      a    b    y    z
    probar('0', '0', '0', '0');
    probar('0', '1', '0', '1');
    probar('1', '0', '0', '1');
    probar('1', '1', '1', '0');
    wait for T;                 -- deja visible el último caso en las ondas

    report "puerta_and: 4 casos OK";
    std.env.finish;             -- fin de la simulación
  end process estimulos;

end architecture sim;
